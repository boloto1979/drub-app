import 'package:drub/core/l10n/app_strings.dart';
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

  @override
  Future<void> addGoal(PracticeGoal goal) async => saved = goal;

  @override
  Future<void> updateGoal(PracticeGoal goal) async => saved = goal;

  @override
  Future<void> setAccumulation(PracticeGoal goal, int newTotal) async =>
      goal.currentCount = newTotal;

  @override
  Future<void> deleteGoal(int id) async => deletedId = id;

  @override
  Stream<PracticeGoal?> watchGoal(int id) => const Stream.empty();

  @override
  Stream<int?> watchLastDayCount(int goalId) => Stream.value(lastDayCount);
}

Future<Widget> testScope(
  Widget child, {
  required PracticeRepository repository,
  List<PracticeGroup> groups = const [],
  bool onboarded = true,
}) async {
  SharedPreferences.setMockInitialValues(
    {'onboarding_done': onboarded, 'locale': 'pt'},
  );
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWith((ref) => prefs),
      practiceRepositoryProvider.overrideWith((ref) => repository),
      practiceGoalsProvider
          .overrideWith((ref) => Stream.value([testGoal('Tara')])),
      practiceGroupsProvider.overrideWith((ref) => Stream.value(groups)),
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

Future<void> loadFonts(WidgetTester tester) => tester.runAsync(
      () => GoogleFonts.pendingFonts().timeout(const Duration(seconds: 10)),
    );
