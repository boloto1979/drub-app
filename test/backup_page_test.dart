import 'package:drub/core/l10n/app_strings.dart';
import 'package:drub/features/backup/data/backup_codec.dart';
import 'package:drub/features/backup/data/google/found_backup.dart';
import 'package:drub/features/backup/data/google/google_backup_failure.dart';
import 'package:drub/features/backup/data/google/google_backup_service.dart';
import 'package:drub/features/backup/presentation/backup_texts.dart';
import 'package:drub/features/backup/presentation/pages/backup_page.dart';
import 'package:drub/features/backup/presentation/pages/found_backup_page.dart';
import 'package:drub/features/backup/providers/google_backup_provider.dart';
import 'package:drub/features/welcome/presentation/pages/welcome_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'support/fake_google.dart';
import 'support/test_app.dart';
import 'support/test_isar.dart';

class FakeGoogleBackupService extends Fake implements GoogleBackupService {
  FoundBackup? found;
  GoogleBackupFailure? failure;
  int backups = 0;
  int restores = 0;

  @override
  Future<bool> backUp(String email, {required String deviceId}) async {
    if (failure != null) throw GoogleBackupException(failure!);
    backups++;
    return true;
  }

  @override
  Future<FoundBackup?> find(String email) async => found;

  @override
  Future<void> restore(FoundBackup found) async => restores++;
}

void main() {
  late FakeGoogleBackupService service;
  late FakeGoogleAuth auth;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    service = FakeGoogleBackupService();
    auth = FakeGoogleAuth(FakeDrive());
  });

  FoundBackup foundBackup() => FoundBackup(
        backups: const <Json>[],
        practices: [
          testGoal('Tara', current: 10800),
          testGoal('Vajrasattva', current: 27108),
        ],
        savedAt: DateTime.now(),
      );

  Future<void> open(
    WidgetTester tester, {
    Widget page = const BackupPage(),
    String language = 'pt',
    bool googleAvailable = true,
  }) async {
    usePhoneScreen(tester, size: const Size(400, 900));
    await tester.pumpWidget(await testScope(
      testPage(page, language: language),
      repository: FakePracticeRepository(),
      googleAvailable: googleAvailable,
      overrides: [
        googleAuthProvider.overrideWithValue(auth),
        googleBackupServiceProvider.overrideWith((ref) => service),
      ],
    ));
    await tester.pump();
    await loadFonts(tester);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('without Google only the file backup shows', (tester) async {
    await open(tester, googleAvailable: false);
    expect(find.text('Continuar com o Google'), findsNothing);
    expect(find.text('Exportar acumulações'), findsOneWidget);
  });

  testWidgets('connecting backs up and disconnecting asks first',
      (tester) async {
    await open(tester);
    await tap(tester, 'Continuar com o Google');
    expect(service.backups, 1);
    expect(find.textContaining('Hoje, '), findsOneWidget);
    expect(find.text('No Google Drive de tara@example.com'), findsOneWidget);

    await tap(tester, 'Desconectar conta');
    await tap(tester, 'Continuar conectado');
    expect(auth.signedOut, isFalse);
    await tap(tester, 'Desconectar conta');
    await tap(tester, 'Desconectar');
    expect(auth.signedOut, isTrue);
    expect(find.text('Continuar com o Google'), findsOneWidget);
  });

  testWidgets('offers what the account already has', (tester) async {
    service.found = foundBackup();
    await open(tester);
    await tap(tester, 'Continuar com o Google');
    expect(find.byType(FoundBackupPage), findsOneWidget);
    expect(find.text('37.908'), findsOneWidget);
    await tap(tester, 'Agora não');
    expect(service.restores, 0);

    await tap(tester, 'Restaurar do Google');
    await tap(tester, 'Restaurar 2 práticas');
    expect(service.restores, 1);
  });

  testWidgets('offline waits for the connection', (tester) async {
    service.failure = GoogleBackupFailure.offline;
    await open(tester);
    await tap(tester, 'Continuar com o Google');
    expect(find.textContaining('Você está sem internet'), findsOneWidget);
    final button = find.widgetWithText(FilledButton, 'Fazer backup agora');
    expect(tester.widget<FilledButton>(button).enabled, isFalse);
  });

  testWidgets('signing in again resumes the backup', (tester) async {
    service.failure = GoogleBackupFailure.signInRequired;
    await open(tester);
    await tap(tester, 'Continuar com o Google');
    expect(find.textContaining('entrar de novo'), findsOneWidget);
    service.failure = null;
    await tap(tester, 'Continuar com o Google');
    expect(find.textContaining('Hoje, '), findsOneWidget);
  });

  testWidgets('welcome restores from Google', (tester) async {
    service.found = foundBackup();
    await open(tester, page: const WelcomePage());
    await tap(tester, 'Já tenho um backup');
    expect(find.text('Escolher um arquivo'), findsOneWidget);
    await tap(tester, 'Continuar com o Google');
    await tap(tester, 'Restaurar 2 práticas');
    expect(service.restores, 1);
  });

  testWidgets('welcome says when the account has no backup', (tester) async {
    await open(tester, page: const WelcomePage());
    await tap(tester, 'Já tenho um backup');
    await tap(tester, 'Continuar com o Google');
    expect(
      find.text('Nenhum backup encontrado nesta conta.'),
      findsOneWidget,
    );
    expect(find.byType(WelcomePage), findsOneWidget);
  });

  testWidgets('dates read naturally in every language', (tester) async {
    final now = DateTime(2026, 12, 23, 22);
    for (final (language, today, yesterday, older) in [
      ('pt', 'hoje, 21:40', 'ontem, 21:40', '12 de dezembro'),
      ('en', 'today, 9:40\u202fPM', 'yesterday, 9:40\u202fPM', 'December 12'),
      ('es', 'hoy, 21:40', 'ayer, 21:40', '12 de diciembre'),
      ('fr', 'aujourd’hui, 21:40', 'hier, 21:40', '12 décembre'),
    ]) {
      await open(tester, language: language);
      final s = S.of(tester.element(find.byType(BackupPage)));
      expect(s.moment(DateTime(2026, 12, 23, 21, 40), now: now), today);
      expect(s.moment(DateTime(2026, 12, 22, 21, 40), now: now), yesterday);
      expect(s.moment(DateTime(2026, 12, 12, 21, 40), now: now), older);
    }
  });
}
