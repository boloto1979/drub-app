import 'package:drub/app.dart';
import 'package:drub/features/practice/data/models/practice_goal.dart';
import 'package:drub/features/practice/data/repositories/practice_repository.dart';
import 'package:drub/features/practice/presentation/pages/add_practice_page.dart';
import 'package:drub/features/practice/presentation/pages/edit_practice_page.dart';
import 'package:drub/features/practice/presentation/pages/practice_detail_page.dart';
import 'package:drub/features/practice/presentation/pages/practice_page.dart';
import 'package:drub/features/practice/providers/practice_providers.dart';
import 'package:drub/features/settings/presentation/pages/language_selection_page.dart';
import 'package:drub/features/settings/presentation/pages/settings_page.dart';
import 'package:drub/shared/providers/preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_isar.dart';

class _FakeRepository extends Fake implements PracticeRepository {
  PracticeGoal? saved;

  @override
  Future<void> addGoal(PracticeGoal goal) async => saved = goal;

  @override
  Stream<PracticeGoal?> watchGoal(int id) => const Stream.empty();
}

void main() {
  late _FakeRepository repo;

  setUp(() {
    // Same as main(): a font missing from assets/fonts must fail the test.
    GoogleFonts.config.allowRuntimeFetching = false;
    repo = _FakeRepository();
  });

  Future<void> loadFonts(WidgetTester tester) => tester.runAsync(
        () => GoogleFonts.pendingFonts().timeout(const Duration(seconds: 10)),
      );

  Future<Widget> scope(Widget child, {bool onboarded = true}) async {
    SharedPreferences.setMockInitialValues(
      {'onboarding_done': onboarded, 'locale': 'pt'},
    );
    final prefs = await SharedPreferences.getInstance();
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWith((ref) => prefs),
        practiceRepositoryProvider.overrideWith((ref) => repo),
        practiceGoalsProvider
            .overrideWith((ref) => Stream.value([testGoal('Tara')])),
        practiceGroupsProvider.overrideWith((ref) => Stream.value([])),
      ],
      child: child,
    );
  }

  testWidgets('first frame skips the language page once chosen', (tester) async {
    await tester.pumpWidget(await scope(const App()));
    expect(find.byType(LanguageSelectionPage), findsNothing);
    expect(find.byType(PracticePage), findsOneWidget);
    await loadFonts(tester);
  });

  testWidgets('first launch asks for the language', (tester) async {
    await tester.pumpWidget(await scope(const App(), onboarded: false));
    await tester.pump();
    expect(find.byType(LanguageSelectionPage), findsOneWidget);
    await loadFonts(tester);
  });

  testWidgets('a practice past its target can be edited', (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    addTearDown(tester.view.resetPhysicalSize);
    final goal = testGoal('Tara', current: 100008);
    await tester.pumpWidget(await scope(
      MaterialApp(home: EditPracticePage(goal: goal, repository: repo)),
    ));
    await tester.pump();

    await tester.enterText(find.byType(TextFormField).first, 'Tara Verde');
    await tester.tap(find.text('SAVE'));
    await tester.pump();

    expect(repo.saved?.practiceName, 'Tara Verde');
    expect(repo.saved?.currentCount, 100008);
    expect(repo.saved?.completedAt, isNotNull);
    await loadFonts(tester);
  });

  testWidgets('every page finds its fonts in the bundle', (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    addTearDown(tester.view.resetPhysicalSize);
    final goal = testGoal('Tara');
    for (final page in [
      const PracticePage(),
      const AddPracticePage(),
      EditPracticePage(goal: goal, repository: repo),
      PracticeDetailPage(goal: goal, repository: repo),
      const SettingsPage(),
      const LanguageSelectionPage(),
    ]) {
      await tester.pumpWidget(await scope(MaterialApp(key: UniqueKey(), home: page)));
      await tester.pump();
      await loadFonts(tester);
    }
  });
}
