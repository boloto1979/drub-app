import 'package:drub/features/practice/data/count_vibration.dart';
import 'package:drub/features/practice/providers/count_vibration_provider.dart';
import 'package:drub/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_app.dart';

class SilentVibration implements CountVibration {
  int malas = 0;

  @override
  Future<void> mala() async => malas++;

  @override
  Future<void> dailyGoalMet() async {}
}

void main() {
  late SilentVibration vibration;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    vibration = SilentVibration();
  });

  Future<void> open(WidgetTester tester, Widget page, String language) async {
    usePhoneScreen(tester, size: const Size(320, 900));
    await tester.pumpWidget(await testScope(
      testPage(page, language: language),
      repository: FakePracticeRepository(),
      overrides: [countVibrationProvider.overrideWithValue(vibration)],
    ));
    await tester.pumpAndSettle();
    await loadFonts(tester);
    await tester.pumpAndSettle();
  }

  testWidgets('vibration starts off and is remembered', (tester) async {
    await open(tester, const SettingsPage(), 'pt');
    bool isOn() => tester.widget<Switch>(find.byType(Switch)).value;
    expect(isOn(), isFalse);

    await tester.tap(find.text('Vibrar ao contar'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(isOn(), isTrue);
    expect(prefs.getBool('vibrate_on_count'), isTrue);
    expect(vibration.malas, 1);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(isOn(), isFalse);
    expect(prefs.getBool('vibrate_on_count'), isFalse);
    expect(vibration.malas, 1);
  });

  testWidgets('settings fit in every language', (tester) async {
    for (final language in ['pt', 'en', 'es', 'fr']) {
      await open(tester, const SettingsPage(), language);
      expect(tester.takeException(), isNull, reason: language);
    }
  });
}
