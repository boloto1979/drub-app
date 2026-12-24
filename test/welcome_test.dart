import 'package:drub/app.dart';
import 'package:drub/core/l10n/app_strings.dart';
import 'package:drub/features/backup/data/file_backup_service.dart';
import 'package:drub/features/backup/providers/backup_providers.dart';
import 'package:drub/features/practice/presentation/pages/practice_page.dart';
import 'package:drub/features/welcome/presentation/pages/welcome_page.dart';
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

  Future<FakeFileBackupService> openWelcome(
    WidgetTester tester, {
    ImportResult result = ImportResult.success,
  }) async {
    usePhoneScreen(tester);
    final backup = FakeFileBackupService(result);
    await tester.pumpWidget(await testScope(
      const App(),
      repository: repo,
      onboarded: false,
      overrides: [
        fileBackupServiceProvider.overrideWith((ref) => backup),
      ],
    ));
    await tester.pump();
    expect(find.byType(WelcomePage), findsOneWidget);
    await loadFonts(tester);
    await tester.pumpAndSettle();
    return backup;
  }

  testWidgets('the phrase and both buttons fit a small phone', (tester) async {
    await openWelcome(tester);
    final title = tester.getRect(
      find.textContaining('Cada mala conta.'),
    );
    final start = tester.getRect(find.text('Começar'));
    final restore = tester.getRect(find.text('Já tenho um backup'));
    expect(title.top, greaterThanOrEqualTo(0));
    expect(title.bottom, lessThanOrEqualTo(start.top));
    expect(restore.bottom, lessThanOrEqualTo(700));
  });

  testWidgets('first frame skips the welcome for who already started',
      (tester) async {
    await tester.pumpWidget(await testScope(const App(), repository: repo));
    expect(find.byType(WelcomePage), findsNothing);
    expect(find.byType(PracticePage), findsOneWidget);
    await loadFonts(tester);
  });

  testWidgets('starting opens the practices and is remembered',
      (tester) async {
    await openWelcome(tester);
    await tester.tap(find.text('Começar'));
    await tester.pumpAndSettle();

    expect(find.byType(PracticePage), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarding_done'), isTrue);
  });

  testWidgets('restoring a backup opens the practices', (tester) async {
    final backup = await openWelcome(tester);
    await tester.tap(find.text('Já tenho um backup'));
    await tester.pumpAndSettle();

    expect(backup.imports, 1);
    expect(find.byType(PracticePage), findsOneWidget);
  });

  testWidgets('a backup that fails keeps the welcome open', (tester) async {
    await openWelcome(tester, result: ImportResult.error);
    await tester.tap(find.text('Já tenho um backup'));
    await tester.pumpAndSettle();

    expect(find.text('Erro ao importar o arquivo.'), findsOneWidget);
    expect(find.byType(WelcomePage), findsOneWidget);
  });

  testWidgets('fits small phones in every language', (tester) async {
    usePhoneScreen(tester, size: const Size(320, 480));
    for (final locale in S.supportedLocales) {
      await tester.pumpWidget(await testScope(
        testPage(const WelcomePage(), language: locale.languageCode),
        repository: repo,
      ));
      await tester.pump();
      await loadFonts(tester);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$locale');
    }
  });
}
