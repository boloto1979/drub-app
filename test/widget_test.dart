import 'package:drub/app.dart';
import 'package:drub/core/l10n/app_strings.dart';
import 'package:drub/features/practice/presentation/pages/accumulate_page.dart';
import 'package:drub/features/practice/presentation/pages/add_practice_page.dart';
import 'package:drub/features/practice/presentation/pages/edit_practice_page.dart';
import 'package:drub/features/practice/presentation/pages/practice_detail_page.dart';
import 'package:drub/features/practice/presentation/pages/practice_page.dart';
import 'package:drub/features/settings/presentation/pages/language_selection_page.dart';
import 'package:drub/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'support/test_app.dart';
import 'support/test_isar.dart';

void main() {
  late FakePracticeRepository repo;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    repo = FakePracticeRepository();
  });

  testWidgets('first frame skips the language page once chosen', (tester) async {
    await tester.pumpWidget(await testScope(const App(), repository: repo));
    expect(find.byType(LanguageSelectionPage), findsNothing);
    expect(find.byType(PracticePage), findsOneWidget);
    await loadFonts(tester);
  });

  testWidgets('first launch asks for the language', (tester) async {
    await tester.pumpWidget(
      await testScope(const App(), repository: repo, onboarded: false),
    );
    await tester.pump();
    expect(find.byType(LanguageSelectionPage), findsOneWidget);
    await loadFonts(tester);
  });

  testWidgets('every page finds its fonts in the bundle', (tester) async {
    useTallScreen(tester);
    final goal = testGoal('Tara');
    for (final page in [
      const PracticePage(),
      const AddPracticePage(),
      EditPracticePage(goal: goal, repository: repo),
      PracticeDetailPage(goal: goal, repository: repo),
      const SettingsPage(),
      const LanguageSelectionPage(),
    ]) {
      await tester.pumpWidget(await testScope(
        MaterialApp(key: UniqueKey(), home: page),
        repository: repo,
      ));
      await tester.pump();
      await loadFonts(tester);
    }
  });

  testWidgets('detail shows the last accumulation', (tester) async {
    useTallScreen(tester);
    repo.lastDayCount = 324;
    await tester.pumpWidget(await testScope(
      MaterialApp(
        home: PracticeDetailPage(goal: testGoal('Tara'), repository: repo),
      ),
      repository: repo,
    ));
    await tester.pumpAndSettle();
    expect(find.text('LAST ACCUMULATION'), findsOneWidget);
    expect(find.text('324'), findsOneWidget);
    await loadFonts(tester);
  });

  testWidgets('detail hides the last accumulation without history',
      (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(await testScope(
      MaterialApp(
        home: PracticeDetailPage(goal: testGoal('Tara'), repository: repo),
      ),
      repository: repo,
    ));
    await tester.pumpAndSettle();
    expect(find.text('LAST ACCUMULATION'), findsNothing);
    await loadFonts(tester);
  });

  testWidgets('closed menu lets taps through', (tester) async {
    await tester.pumpWidget(await testScope(const App(), repository: repo));
    await tester.pumpAndSettle();
    await loadFonts(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('CONFIG.'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsNothing);

    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CONFIG.'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('manual count replaces the session count', (tester) async {
    useTallScreen(tester);
    final goal = testGoal('Tara', current: 500);
    await tester.pumpWidget(await testScope(
      MaterialApp(home: AccumulatePage(goal: goal, repository: repo)),
      repository: repo,
    ));
    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '300');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.text('300'), findsOneWidget);
    expect(goal.currentCount, 800);
    await loadFonts(tester);
  });

  test('numbers follow the language', () {
    expect(S.forLocale(const Locale('pt')).number(100000), '100.000');
    expect(S.forLocale(const Locale('en')).number(100000), '100,000');
  });
}
