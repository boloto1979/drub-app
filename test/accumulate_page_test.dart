import 'package:drub/features/practice/data/count_vibration.dart';
import 'package:drub/features/practice/data/models/practice_goal.dart';
import 'package:drub/features/practice/presentation/pages/accumulate_page.dart';
import 'package:drub/features/practice/providers/count_vibration_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

import 'support/test_app.dart';
import 'support/test_isar.dart';

class FakeCountVibration implements CountVibration {
  final events = <String>[];

  @override
  Future<void> mala() async => events.add('mala');

  @override
  Future<void> dailyGoalMet() async => events.add('goal');
}

class FakeWakelock extends Fake implements WakelockPlusPlatformInterface {
  final changes = <bool>[];

  @override
  Future<void> toggle({required bool enable}) async => changes.add(enable);
}

void main() {
  late FakePracticeRepository repo;
  late FakeCountVibration vibration;
  late FakeWakelock wakelock;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    repo = FakePracticeRepository();
    vibration = FakeCountVibration();
    wakelock = FakeWakelock();
    final original = wakelockPlusPlatformInstance;
    wakelockPlusPlatformInstance = wakelock;
    addTearDown(() => wakelockPlusPlatformInstance = original);
  });

  Future<void> open(
    WidgetTester tester,
    PracticeGoal goal, {
    String language = 'pt',
    bool vibrate = false,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(await testScope(
      MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        child: testPage(
          AccumulatePage(goal: goal, repository: repo),
          language: language,
        ),
      ),
      repository: repo,
      overrides: [countVibrationProvider.overrideWithValue(vibration)],
    ));
    await tester.pumpAndSettle();
    await loadFonts(tester);
    await tester.pumpAndSettle();
    if (vibrate) {
      await ProviderScope.containerOf(tester.element(find.byType(Scaffold)))
          .read(vibrateOnCountProvider.notifier)
          .change(true);
      vibration.events.clear();
    }
  }

  testWidgets('counts, shows today and undoes the last mala', (tester) async {
    usePhoneScreen(tester);
    final goal = testGoal('Tara', current: 45252)..dailyGoal = 324;
    repo.todayCount = 108;
    await open(tester, goal);
    expect(find.text('Hoje 108 de 324', findRichText: true), findsOneWidget);
    expect(find.text('Desfazer'), findsNothing);

    await tester.tap(find.text('Adicionar mala'));
    await tester.pumpAndSettle();
    expect(find.text('45.360 de 100.000'), findsOneWidget);
    expect(find.text('Hoje 216 de 324', findRichText: true), findsOneWidget);

    await tester.tap(find.text('Adicionar mala'));
    await tester.pumpAndSettle();
    expect(find.text('Meta cumprida'), findsOneWidget);

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(find.text('45.360 de 100.000'), findsOneWidget);
    expect(find.text('Meta cumprida'), findsNothing);
    expect(find.text('Desfazer'), findsNothing);
  });

  testWidgets('does not vibrate unless it is turned on', (tester) async {
    usePhoneScreen(tester);
    await open(tester, testGoal('Tara')..dailyGoal = 108);
    await tester.tap(find.text('Adicionar mala'));
    await tester.pumpAndSettle();
    expect(vibration.events, isEmpty);
  });

  testWidgets('vibrates differently when the goal is met', (tester) async {
    usePhoneScreen(tester);
    await open(tester, testGoal('Tara')..dailyGoal = 216, vibrate: true);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Adicionar mala'));
      await tester.pumpAndSettle();
    }
    expect(vibration.events, ['mala', 'goal', 'mala']);
  });

  testWidgets('keeps the screen on only while counting', (tester) async {
    usePhoneScreen(tester);
    await open(tester, testGoal('Tara'));
    expect(wakelock.changes, [true]);
    await tester.pumpWidget(const SizedBox());
    expect(wakelock.changes, [true, false]);
  });

  testWidgets('fits small, wide and large text screens in every language',
      (tester) async {
    for (final language in ['pt', 'en', 'es', 'fr']) {
      for (final (size, scale) in [
        (const Size(320, 568), 1.0),
        (const Size(320, 568), 1.6),
        (const Size(640, 320), 1.0),
        (const Size(844, 390), 1.6),
        (const Size(390, 844), 2.0),
      ]) {
        usePhoneScreen(tester, size: size);
        final goal = testGoal('Vajrasattva', current: 1111111, target: 1111111)
          ..dailyGoal = 10800
          ..malaSize = 1;
        repo.todayCount = 1080;
        await open(tester, goal, language: language, textScale: scale);
        await tester.tap(find.byIcon(Icons.add));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.undo), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$language $size');
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}
