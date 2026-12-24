import 'package:drub/features/practice/data/models/practice_group.dart';
import 'package:drub/features/practice/presentation/pages/add_practice_page.dart';
import 'package:drub/features/practice/presentation/pages/edit_practice_page.dart';
import 'package:drub/features/practice/presentation/pages/manage_groups_page.dart';
import 'package:drub/features/practice/presentation/pages/practice_detail_page.dart';
import 'package:drub/features/practice/presentation/pages/practice_page.dart';
import 'package:drub/features/practice/providers/practice_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'support/test_app.dart';
import 'support/test_isar.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('practice pages fit a small phone in every language',
      (tester) async {
    final repo = FakePracticeRepository()..lastDayCount = 11111;
    final group = PracticeGroup()
      ..id = 1
      ..name = 'Práticas preliminares do ngöndro completo'
      ..sortOrder = 0;
    final goal = testGoal('Cem mil prostrações', current: 111111, target: 1111111)
      ..id = 1
      ..groupId = 1
      ..dailyGoal = 1080
      ..lastAccumulatedAt = DateTime(2026, 9, 30);

    Future<void> open(Widget page, String language) async {
      await tester.pumpWidget(await testScope(
        testPage(page, language: language),
        repository: repo,
        groups: [group],
        overrides: [
          practiceGoalsProvider.overrideWith((ref) => Stream.value([goal])),
        ],
      ));
      await tester.pumpAndSettle();
      await loadFonts(tester);
      await tester.pumpAndSettle();
    }

    final pages = [
      const PracticePage(),
      PracticeDetailPage(goal: goal, repository: repo),
      const AddPracticePage(),
      EditPracticePage(goal: goal, repository: repo),
      const ManageGroupsPage(),
    ];

    usePhoneScreen(tester, size: const Size(1200, 4000));
    for (final page in pages) {
      await open(page, 'pt');
    }

    usePhoneScreen(tester, size: const Size(320, 640));
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final language in ['pt', 'en', 'es', 'fr']) {
      for (final scale in [1.0, 1.3]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        for (final page in pages) {
          await open(page, language);
          expect(
            tester.takeException(),
            isNull,
            reason: '$language $scale $page',
          );
        }
      }
    }
  });
}
