import 'package:drub/core/l10n/app_strings.dart';
import 'package:drub/features/practice/data/models/practice_goal.dart';
import 'package:drub/features/practice/data/models/practice_group.dart';
import 'package:drub/features/practice/presentation/pages/add_practice_page.dart';
import 'package:drub/features/practice/presentation/pages/edit_practice_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'support/test_app.dart';
import 'support/test_isar.dart';

const _name = 0;
const _target = 1;
const _current = 2;
const _daily = 3;
const _mala = 4;

void main() {
  late FakePracticeRepository repo;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    repo = FakePracticeRepository();
  });

  Future<void> open(WidgetTester tester, Widget page) async {
    useTallScreen(tester);
    await tester.pumpWidget(await testScope(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: S.supportedLocales,
        localizationsDelegates: S.localizationsDelegates,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => page),
                  ),
                  child: const Text('detail'),
                ),
              ),
            ),
            child: const Text('list'),
          ),
        ),
      ),
      repository: repo,
      groups: [
        PracticeGroup()
          ..id = 7
          ..name = 'Ngöndro',
      ],
    ));
    await tester.tap(find.text('list'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('detail'));
    await tester.pumpAndSettle();
    await loadFonts(tester);
  }

  Future<void> fill(WidgetTester tester, int field, String text) =>
      tester.enterText(find.byType(TextFormField).at(field), text);

  PracticeGoal editable({int current = 500}) =>
      testGoal('Tara', current: current, target: 1000)
        ..id = 3
        ..dailyGoal = 10
        ..groupId = 7
        ..imagePath = null;

  testWidgets('adds a practice', (tester) async {
    await open(tester, const AddPracticePage());
    await fill(tester, _name, ' Tara ');
    await fill(tester, _target, '1000');
    await fill(tester, _current, '200');
    await fill(tester, _daily, '100');
    await tester.tap(find.text('111'));
    await tester.tap(find.text('No group'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ngöndro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ADD PRACTICE'));
    await tester.pumpAndSettle();

    final goal = repo.saved!;
    expect(goal.practiceName, 'Tara');
    expect(goal.targetCount, 1000);
    expect(goal.currentCount, 200);
    expect(goal.dailyGoal, 100);
    expect(goal.malaSize, 111);
    expect(goal.groupId, 7);
    expect(goal.lastAccumulatedAt, isNotNull);
    expect(goal.completedAt, isNull);
    expect(find.text('detail'), findsOneWidget);
  });

  testWidgets('a new practice only needs name and target', (tester) async {
    await open(tester, const AddPracticePage());
    await tester.tap(find.text('ADD PRACTICE'));
    await tester.pumpAndSettle();
    expect(repo.saved, isNull);
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('Enter a valid number'), findsOneWidget);

    await fill(tester, _name, 'Tara');
    await fill(tester, _target, '1000');
    await tester.tap(find.text('ADD PRACTICE'));
    await tester.pumpAndSettle();

    final goal = repo.saved!;
    expect(goal.currentCount, 0);
    expect(goal.malaSize, 108);
    expect(goal.dailyGoal, isNull);
    expect(goal.groupId, isNull);
    expect(goal.lastAccumulatedAt, isNull);
  });

  testWidgets('edits a practice', (tester) async {
    await open(
      tester,
      EditPracticePage(goal: editable(), repository: repo),
    );
    await fill(tester, _current, '1000');
    await fill(tester, _mala, '116');
    await tester.tap(find.text('Ngöndro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No group'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SAVE'));
    await tester.pumpAndSettle();

    final goal = repo.saved!;
    expect(goal.id, 3);
    expect(goal.practiceName, 'Tara');
    expect(goal.malaSize, 116);
    expect(goal.groupId, isNull);
    expect(goal.completedAt, isNotNull);
    expect(goal.startedAt, DateTime(2026, 1, 10));
    expect(find.text('detail'), findsOneWidget);
  });

  testWidgets('lowering the total reopens a finished practice', (tester) async {
    final goal = editable(current: 1000)..completedAt = DateTime(2026, 2);
    await open(tester, EditPracticePage(goal: goal, repository: repo));
    await fill(tester, _current, '');
    await tester.tap(find.text('SAVE'));
    await tester.pumpAndSettle();
    expect(repo.saved, isNull);

    await fill(tester, _current, '900');
    await tester.tap(find.text('SAVE'));
    await tester.pumpAndSettle();
    expect(repo.saved!.completedAt, isNull);
  });

  testWidgets('a practice past its target can be edited', (tester) async {
    final goal = editable(current: 1008);
    await open(tester, EditPracticePage(goal: goal, repository: repo));
    await fill(tester, _name, 'Tara Verde');
    await tester.tap(find.text('SAVE'));
    await tester.pumpAndSettle();

    expect(repo.saved!.practiceName, 'Tara Verde');
    expect(repo.saved!.currentCount, 1008);
  });

  testWidgets('deleting asks first and returns to the list', (tester) async {
    final goal = editable();
    await open(tester, EditPracticePage(goal: goal, repository: repo));
    await tester.tap(find.text('DELETE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();
    expect(repo.deletedId, isNull);

    await tester.tap(find.text('DELETE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('DELETE').last);
    await tester.pumpAndSettle();
    expect(repo.deletedId, 3);
    expect(find.text('list'), findsOneWidget);
  });
}
