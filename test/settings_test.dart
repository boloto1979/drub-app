import 'dart:io';

import 'package:drub/core/l10n/app_strings.dart';
import 'package:drub/features/practice/data/count_vibration.dart';
import 'package:drub/features/practice/providers/count_vibration_provider.dart';
import 'package:drub/features/privacy/presentation/pages/privacy_page.dart';
import 'package:drub/features/privacy/privacy_policy.dart';
import 'package:drub/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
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

  setUpAll(initializeDateFormatting);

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

  testWidgets('settings lead to the privacy page', (tester) async {
    await open(tester, const SettingsPage(), 'pt');
    await tester.ensureVisible(find.text('Privacidade'));
    await tester.tap(find.text('Privacidade'));
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyPage), findsOneWidget);
    expect(find.text('Atualizada em 24 de dez. de 2026'), findsOneWidget);
  });

  testWidgets('the address is copied when there is no email app',
      (tester) async {
    String? opened;
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async {
        opened = (call.arguments as Map)['url'] as String;
        return false;
      },
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await open(tester, const PrivacyPage(), 'pt');
    final email = find.text(PrivacyPolicy.contactEmail);
    await tester.ensureVisible(email);
    await tester.tap(email);
    await tester.pumpAndSettle();
    expect(opened, 'mailto:${PrivacyPolicy.contactEmail}');
    expect(copied, PrivacyPolicy.contactEmail);
    expect(find.textContaining('foi copiado'), findsOneWidget);
  });

  test('the public privacy page has the same text as the app', () {
    final page = File('PRIVACY.md').readAsStringSync();
    for (final locale in S.supportedLocales) {
      final s = lookupS(locale);
      for (final text in [
        s.privacyTitle,
        s.privacyIntro,
        s.privacyStoredText,
        s.privacyGoogleText,
        s.privacyPhoneText,
        s.privacyFileText,
        s.privacyDeleteText,
        s.privacyContactText,
        PrivacyPolicy.contactEmail,
        s.updatedOn(s.date(PrivacyPolicy.updatedOn)),
      ]) {
        expect(page, contains(text), reason: '$locale');
      }
    }
  });

  testWidgets('settings and privacy fit in every language', (tester) async {
    for (final language in ['pt', 'en', 'es', 'fr']) {
      for (final page in [const SettingsPage(), const PrivacyPage()]) {
        await open(tester, page, language);
        expect(tester.takeException(), isNull, reason: '$language $page');
      }
    }
  });
}
