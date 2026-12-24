import 'package:drub/app.dart';
import 'package:drub/core/l10n/app_strings.dart';
import 'package:drub/features/practice/presentation/pages/practice_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_app.dart';

void main() {
  late FakePracticeRepository repo;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    repo = FakePracticeRepository();
  });

  Future<void> open(WidgetTester tester, {String? chosen}) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(
      await testScope(const App(), repository: repo, language: chosen),
    );
    await tester.pumpAndSettle();
    await loadFonts(tester);
    await tester.pumpAndSettle();
  }

  String current(WidgetTester tester) =>
      S.of(tester.element(find.byType(PracticePage))).localeName;

  testWidgets('follows the phone language', (tester) async {
    for (final (phone, expected) in [
      ([const Locale('fr', 'CA')], 'fr'),
      ([const Locale('es', 'MX')], 'es'),
      ([const Locale('pt', 'BR')], 'pt'),
      ([const Locale('ja'), const Locale('es')], 'es'),
      ([const Locale('ja')], 'en'),
    ]) {
      usePhoneLanguage(tester, phone);
      await open(tester);
      expect(current(tester), expected, reason: '$phone');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('keeps the language chosen before', (tester) async {
    usePhoneLanguage(tester, [const Locale('fr')]);
    await open(tester, chosen: 'pt');
    expect(current(tester), 'pt');
  });

  testWidgets('settings change the language and go back to the phone one',
      (tester) async {
    usePhoneLanguage(tester, [const Locale('pt', 'BR')]);
    await open(tester);
    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CONFIG.'));
    await tester.pumpAndSettle();
    expect(find.text('Igual ao do celular'), findsOneWidget);

    await tester.tap(find.text('Português'));
    await tester.pumpAndSettle();
    expect(find.text('Agora: Português'), findsOneWidget);
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(find.text('Gérer les groupes'), findsOneWidget);
    expect(find.text('Identique au téléphone'), findsNothing);
    expect(prefs.getString('locale'), 'fr');

    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Identique au téléphone'));
    await tester.pumpAndSettle();
    expect(find.text('Gerenciar grupos'), findsOneWidget);
    expect(prefs.getString('locale'), isNull);
  });
}
