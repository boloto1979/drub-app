import 'dart:convert';
import 'dart:io';

import 'package:drub/features/practice/data/models/practice_entry.dart';
import 'package:drub/features/practice/data/models/practice_goal.dart';
import 'package:drub/features/practice/data/models/practice_group.dart';
import 'package:drub/features/practice/data/practice_image_store.dart';
import 'package:drub/features/practice/data/repositories/group_repository.dart';
import 'package:drub/features/practice/data/repositories/practice_repository.dart';
import 'package:drub/features/settings/data/backup/backup_codec.dart';
import 'package:drub/features/settings/data/backup/backup_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';

import 'support/test_isar.dart';

void main() {
  late Directory temp;
  late Directory imagesDir;
  late PracticeImageStore images;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('drub_backup_test');
    imagesDir = Directory('${temp.path}/practice_images');
    images = PracticeImageStore(imagesDir);
    addTearDown(() => temp.delete(recursive: true));
  });

  Map<String, dynamic> viaJson(Map<String, dynamic> data) =>
      jsonDecode(jsonEncode(data)) as Map<String, dynamic>;

  test('restores groups, images and history on another device', () async {
    final source = await openTestIsar();
    final image = File('${temp.path}/tara.jpg')..writeAsBytesSync([1, 2, 3]);
    await GroupRepository(source).addGroup('Vazio');
    await GroupRepository(source).addGroup('Ngöndro');
    final ngondro = (await GroupRepository(source).getAll()).last;
    final goal = testGoal('Tara')
      ..groupId = ngondro.id
      ..imagePath = image.path;
    await PracticeRepository(source).addGoal(goal);
    await PracticeRepository(source).addAccumulation(goal, 108);
    await PracticeRepository(source).addGoal(goal..practiceName = 'Tara Verde');
    final data = viaJson(await BackupRepository(source).build());
    image.deleteSync();

    final target = await openTestIsar();
    await GroupRepository(target).addGroup('Outro');
    await PracticeRepository(target).addGoal(testGoal('Chenrezig'));
    await BackupRepository(target).restore(data, images);

    final restored = (await PracticeRepository(target).getAll())
        .singleWhere((g) => g.practiceName == 'Tara Verde');
    final groups = await GroupRepository(target).getAll();
    expect(groups.map((g) => g.name), ['Outro', 'Ngöndro']);
    expect(restored.groupId, groups.last.id);
    expect(restored.currentCount, 108);
    expect(File(restored.imagePath!).readAsBytesSync(), [1, 2, 3]);
    expect(restored.imagePath, startsWith(imagesDir.path));
    expect(await PracticeRepository(target).getTodayCount(restored.id), 108);
  });

  test('importing twice changes nothing the second time', () async {
    final source = await openTestIsar();
    final goal = testGoal('Tara');
    await PracticeRepository(source).addGoal(goal);
    await PracticeRepository(source).addAccumulation(goal, 108);
    final data = viaJson(await BackupRepository(source).build());

    final target = await openTestIsar();
    await BackupRepository(target).restore(data, images);
    await BackupRepository(target).restore(data, images);

    expect(await target.practiceGoals.count(), 1);
    expect(await target.practiceEntrys.count(), 1);
  });

  test('still reads version 1', () async {
    final isar = await openTestIsar();
    await BackupRepository(isar).restore({
      'version': 1,
      'goals': [
        {
          'practiceName': 'Tara',
          'targetCount': 1000,
          'currentCount': 108,
          'imagePath': '/other/device/tara.jpg',
          'startedAt': '2026-01-10T00:00:00.000',
        },
      ],
      'entries': [
        {'practiceName': 'Tara', 'count': 108, 'date': '2026-02-01T00:00:00.000'},
        {'practiceName': 'Old', 'count': 5, 'date': '2026-02-01T00:00:00.000'},
      ],
    }, images);

    final goal = (await isar.practiceGoals.where().findAll()).single;
    final entry = (await isar.practiceEntrys.where().findAll()).single;
    expect(goal.imagePath, isNull);
    expect(entry.goalId, goal.id);
  });

  test('a broken file leaves nothing behind', () async {
    final source = await openTestIsar();
    final image = File('${temp.path}/tara.jpg')..writeAsBytesSync([1]);
    await PracticeRepository(source)
        .addGoal(testGoal('Tara')..imagePath = image.path);
    final data = viaJson(await BackupRepository(source).build());
    final goalId = (data['goals'] as List).first['id'];
    (data['entries'] as List).add({'goalId': goalId, 'count': 'x'});

    final target = await openTestIsar();
    await expectLater(
      BackupRepository(target).restore(data, images),
      throwsA(anything),
    );

    expect(await target.practiceGoals.count(), 0);
    expect(await target.practiceGroups.count(), 0);
    expect(imagesDir.listSync(), isEmpty);
  });

  test('refuses an unknown version', () async {
    final isar = await openTestIsar();
    await expectLater(
      BackupRepository(isar).restore({'version': 99}, images),
      throwsA(isA<UnsupportedBackupVersion>()),
    );
  });
}
