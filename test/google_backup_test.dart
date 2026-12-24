import 'dart:io';

import 'package:drub/features/backup/data/backup_repository.dart';
import 'package:drub/features/backup/data/google/google_backup_failure.dart';
import 'package:drub/features/backup/data/google/google_backup_service.dart';
import 'package:drub/features/backup/providers/google_backup_provider.dart';
import 'package:drub/features/practice/data/practice_image_store.dart';
import 'package:drub/features/practice/data/repositories/group_repository.dart';
import 'package:drub/features/practice/data/repositories/practice_repository.dart';
import 'package:drub/shared/providers/isar_provider.dart';
import 'package:drub/shared/providers/preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_google.dart';
import 'support/test_isar.dart';

class Phone {
  Phone(this.isar, this.container);

  final Isar isar;
  final ProviderContainer container;

  PracticeRepository get practices => PracticeRepository(isar);

  GoogleBackupNotifier get google =>
      container.read(googleBackupNotifierProvider.notifier);

  GoogleBackupFailure? get failure =>
      container.read(googleBackupNotifierProvider).failure;

  DateTime? get lastBackupAt =>
      container.read(googleBackupNotifierProvider).lastBackupAt;

  Future<Map<String, int>> counts() async => {
        for (final goal in await practices.getAll())
          goal.practiceName: goal.currentCount,
      };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeDrive drive;
  late FakeGoogleAuth auth;
  late Directory temp;

  setUp(() async {
    drive = FakeDrive();
    auth = FakeGoogleAuth(drive);
    temp = await Directory.systemTemp.createTemp('drub_google_test');
    addTearDown(() => temp.delete(recursive: true));
  });

  Future<Phone> newPhone({bool connected = true}) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final isar = await openTestIsar();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWith((ref) => prefs),
      googleAuthProvider.overrideWithValue(auth),
      googleBackupAvailableProvider.overrideWithValue(true),
      isarProvider.overrideWith((ref) => isar),
      googleBackupServiceProvider.overrideWith(
        (ref) => GoogleBackupService(
          auth,
          BackupRepository(isar),
          openImages: () async =>
              PracticeImageStore(Directory('${temp.path}/images')),
        ),
      ),
    ]);
    addTearDown(container.dispose);
    await container.read(sharedPreferencesProvider.future);
    final phone = Phone(isar, container);
    if (connected) expect(await phone.google.connect(), isTrue);
    return phone;
  }

  Future<void> addPractice(Phone phone, String name, int count) async {
    final goal = testGoal(name);
    await phone.practices.addGoal(goal);
    await phone.practices.addAccumulation(goal, count);
  }

  test('a new phone gets practices, groups and history back', () async {
    final old = await newPhone();
    await GroupRepository(old.isar).addGroup('Ngöndro');
    final group = (await GroupRepository(old.isar).getAll()).single;
    final image = File('${temp.path}/tara.jpg')..writeAsBytesSync([1, 2, 3]);
    final goal = testGoal('Prática da Tārā')
      ..groupId = group.id
      ..imagePath = image.path;
    await old.practices.addGoal(goal);
    await old.practices.addAccumulation(goal, 324);
    await old.google.backUp();
    expect(old.lastBackupAt, isNotNull);

    final saved = drive.read(drive.files.keys.single);
    expect(saved['goals'], [containsPair('image', null)]);
    expect(saved.toString(), isNot(contains('tara.jpg')));

    final phone = await newPhone();
    final found = (await phone.google.find())!;
    expect(found.total, 324);
    expect(found.practices.single.practiceName, 'Prática da Tārā');
    await phone.google.restore(found);

    final restored = (await phone.practices.getAll()).single;
    final groups = await GroupRepository(phone.isar).getAll();
    expect(restored.currentCount, 324);
    expect(restored.imagePath, isNull);
    expect(restored.groupId, groups.single.id);
    expect(await phone.practices.getTodayCount(restored.id), 324);
    expect(await phone.google.find(), isNull);
  });

  test('a second backup from the same phone updates its file', () async {
    final phone = await newPhone();
    await addPractice(phone, 'Tara', 108);
    await phone.google.backUp();
    await addPractice(phone, 'Chenrezig', 216);
    await phone.google.backUp();

    expect(drive.uploads, 2);
    expect(drive.files, hasLength(1));
    expect(drive.read(drive.files.keys.single)['goals'], hasLength(2));
  });

  test('a new phone never overwrites the backup of the old one', () async {
    final old = await newPhone();
    await addPractice(old, 'Tara', 5000);
    await old.google.backUp();

    final empty = await newPhone();
    await empty.google.backUp();
    expect(drive.files, hasLength(1));
    expect(empty.lastBackupAt, isNull);

    await addPractice(empty, 'Chenrezig', 108);
    await empty.google.backUp();
    expect(drive.files, hasLength(2));

    final third = await newPhone();
    await third.google.restore((await third.google.find())!);
    expect(await third.counts(), {'Chenrezig': 108, 'Tara': 5000});
  });

  test('the newest count wins between phones', () async {
    final old = await newPhone();
    await addPractice(old, 'Tara', 500);
    await old.google.backUp();
    final current = await newPhone();
    await addPractice(current, 'Tara', 9000);
    await current.google.backUp();

    final phone = await newPhone();
    final found = (await phone.google.find())!;
    expect(found.total, 9000);
    await phone.google.restore(found);
    expect(await phone.counts(), {'Tara': 9000});
  });

  test('renews an expired access without asking', () async {
    final phone = await newPhone();
    await addPractice(phone, 'Tara', 108);
    drive.tokenExpired = true;
    await phone.google.backUp();
    expect(phone.failure, isNull);
    expect(drive.uploads, 1);
  });

  test('tells each failure apart and recovers', () async {
    final phone = await newPhone();
    await addPractice(phone, 'Tara', 108);
    final now = DateTime.now();

    drive.offline = true;
    await phone.google.backUp();
    expect(phone.failure, GoogleBackupFailure.offline);
    expect(phone.google.isDue(now), isTrue);

    drive
      ..offline = false
      ..refusal = 'storageQuotaExceeded';
    await phone.google.backUp();
    expect(phone.failure, GoogleBackupFailure.driveFull);

    drive.refusal = null;
    auth.accessRevoked = true;
    await phone.google.backUp();
    expect(phone.failure, GoogleBackupFailure.signInRequired);
    expect(phone.lastBackupAt, isNull);

    await phone.google.connect();
    await phone.google.backUp();
    expect(phone.failure, isNull);
    expect(phone.lastBackupAt, isNotNull);
  });

  test('is due once a day and only after a change', () async {
    final phone = await newPhone();
    await addPractice(phone, 'Tara', 108);
    final today = DateTime.now();
    final tomorrow = DateTime(today.year, today.month, today.day + 1, 12);
    expect(phone.google.isDue(today), isTrue);

    await phone.google.backUp();
    expect(phone.google.isDue(tomorrow), isFalse);

    await phone.google.markChanged();
    expect(phone.google.isDue(today), isFalse);
    expect(phone.google.isDue(tomorrow), isTrue);

    await phone.google.setAutomatic(false);
    expect(phone.google.isDue(tomorrow), isFalse);
  });

  test('opening the app backs up what was left pending', () async {
    final phone = await newPhone();
    await addPractice(phone, 'Tara', 108);
    phone.container.invalidate(sharedPreferencesProvider);
    await phone.container.read(automaticBackupProvider.future);
    for (var i = 0; i < 100 && drive.uploads == 0; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(drive.uploads, 1);
  });

  test('cancelling the sign in changes nothing', () async {
    auth.account = null;
    final phone = await newPhone(connected: false);
    expect(await phone.google.connect(), isFalse);
    expect(phone.google.isDue(DateTime.now()), isFalse);
  });

  test('disconnecting keeps the backup in Drive', () async {
    final phone = await newPhone();
    await addPractice(phone, 'Tara', 108);
    await phone.google.backUp();
    await phone.google.disconnect();

    expect(auth.signedOut, isTrue);
    expect(drive.files, hasLength(1));
    expect(phone.lastBackupAt, isNull);
    await phone.google.backUp();
    expect(drive.uploads, 1);
    expect(await phone.counts(), {'Tara': 108});
  });
}
