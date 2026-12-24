import 'package:drub/core/l10n/app_strings.dart';
import 'package:drub/features/backup/data/file_backup_service.dart';
import 'package:drub/features/backup/providers/google_backup_provider.dart';
import 'package:drub/features/practice/data/models/accumulation_record.dart';
import 'package:drub/features/practice/data/models/practice_goal.dart';
import 'package:drub/features/practice/data/models/practice_group.dart';
import 'package:drub/features/practice/data/repositories/practice_repository.dart';
import 'package:drub/features/practice/providers/practice_providers.dart';
import 'package:drub/shared/providers/preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_isar.dart';

class FakePracticeRepository extends Fake implements PracticeRepository {
  PracticeGoal? saved;
  int? deletedId;
  int? lastDayCount;
  int todayCount = 0;

  @override
  Future<void> addGoal(PracticeGoal goal) async => saved = goal;

  @override
  Future<void> updateGoal(PracticeGoal goal) async => saved = goal;

  @override
  Future<AccumulationRecord> addAccumulation(
    PracticeGoal goal,
    int count,
  ) async {
    goal.currentCount += count;
    todayCount += count;
    return AccumulationRecord(
      entryId: 1,
      count: count,
      accumulatedBefore: null,
      completedBefore: null,
    );
  }

  @override
  Future<void> undoAccumulation(
    PracticeGoal goal,
    AccumulationRecord record,
  ) async {
    goal.currentCount -= record.count;
    todayCount -= record.count;
  }

  @override
  Future<void> setAccumulation(PracticeGoal goal, int newTotal) async {
    todayCount += newTotal - goal.currentCount;
    goal.currentCount = newTotal;
  }

  @override
  Future<int> getTodayCount(int goalId) async => todayCount;

  @override
  Future<void> deleteGoal(int id) async => deletedId = id;

  @override
  Stream<PracticeGoal?> watchGoal(int id) => const Stream.empty();

  @override
  Stream<int?> watchLastDayCount(int goalId) => Stream.value(lastDayCount);
}

class FakeFileBackupService extends Fake implements FileBackupService {
  FakeFileBackupService(this.result);

  final ImportResult result;
  int imports = 0;

  @override
  Future<ImportResult> importBackup() async {
    imports++;
    return result;
  }
}

Future<Widget> testScope(
  Widget child, {
  required PracticeRepository repository,
  List<PracticeGroup> groups = const [],
  bool onboarded = true,
  String? language = 'pt',
  bool googleAvailable = false,
  List<Override> overrides = const [],
}) async {
  SharedPreferences.setMockInitialValues({
    'onboarding_done': onboarded,
    if (language != null) 'locale': language,
  });
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWith((ref) => prefs),
      practiceRepositoryProvider.overrideWith((ref) => repository),
      practiceGoalsProvider
          .overrideWith((ref) => Stream.value([testGoal('Tara')])),
      practiceGroupsProvider.overrideWith((ref) => Stream.value(groups)),
      googleBackupAvailableProvider.overrideWithValue(googleAvailable),
      ...overrides,
    ],
    child: child,
  );
}

Widget testPage(Widget page, {String language = 'en'}) => MaterialApp(
      key: UniqueKey(),
      locale: Locale(language),
      supportedLocales: S.supportedLocales,
      localizationsDelegates: S.localizationsDelegates,
      home: page,
    );

void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 4000);
  addTearDown(tester.view.resetPhysicalSize);
}

void usePhoneScreen(WidgetTester tester, {Size size = const Size(360, 700)}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void usePhoneLanguage(WidgetTester tester, List<Locale> locales) {
  tester.platformDispatcher.localesTestValue = locales;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

Future<void> loadFonts(WidgetTester tester) => tester.runAsync(
      () => GoogleFonts.pendingFonts().timeout(const Duration(seconds: 10)),
    );
