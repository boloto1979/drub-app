import 'package:flutter/material.dart' show AppLifecycleListener, DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../shared/providers/isar_provider.dart';
import '../../../shared/providers/preferences_provider.dart';
import '../data/backup_repository.dart';
import '../data/google/automatic_backup.dart';
import '../data/google/found_backup.dart';
import '../data/google/google_auth.dart';
import '../data/google/google_backup_config.dart';
import '../data/google/google_backup_failure.dart';
import '../data/google/google_backup_preferences.dart';
import '../data/google/google_backup_service.dart';
import 'google_backup_state.dart';

part 'google_backup_provider.g.dart';

@riverpod
bool googleBackupAvailable(Ref ref) => GoogleBackupConfig.isAvailable;

@Riverpod(keepAlive: true)
GoogleAuth googleAuth(Ref ref) => GoogleSignInAuth();

@Riverpod(keepAlive: true)
Future<GoogleBackupService> googleBackupService(Ref ref) async =>
    GoogleBackupService(
      ref.watch(googleAuthProvider),
      BackupRepository(await ref.watch(isarProvider.future)),
    );

@Riverpod(keepAlive: true)
class GoogleBackupNotifier extends _$GoogleBackupNotifier {
  Future<void>? _running;

  @override
  GoogleBackupState build() {
    final prefs = ref.watch(sharedPreferencesProvider).valueOrNull;
    return prefs == null
        ? const GoogleBackupState()
        : _read(GoogleBackupPreferences(prefs));
  }

  bool isDue(DateTime now) {
    final prefs = ref.read(sharedPreferencesProvider).valueOrNull;
    if (prefs == null || !state.connected) return false;
    if (state.failure == GoogleBackupFailure.offline) return true;
    return state.automatic &&
        GoogleBackupPreferences(prefs).pending &&
        !DateUtils.isSameDay(state.lastBackupAt, now);
  }

  Future<bool> connect() async {
    final String? email;
    try {
      email = await ref.read(googleAuthProvider).connect();
    } catch (error) {
      throw GoogleBackupException(GoogleBackupFailure.from(error));
    }
    if (email == null) return false;
    final prefs = await _preferences();
    await prefs.connect(email);
    state = _read(prefs);
    return true;
  }

  Future<void> disconnect() async {
    await ref.read(googleAuthProvider).signOut();
    final prefs = await _preferences();
    await prefs.disconnect();
    state = _read(prefs);
  }

  Future<void> setAutomatic(bool value) async {
    final prefs = await _preferences();
    await prefs.setAutomatic(value);
    state = _read(prefs, failure: state.failure);
  }

  Future<void> markChanged() async => (await _preferences()).setPending(true);

  Future<void> backUp() =>
      _running ??= _backUp().whenComplete(() => _running = null);

  Future<FoundBackup?> find() async {
    final service = await ref.read(googleBackupServiceProvider.future);
    try {
      return await service.find(state.email!);
    } on GoogleBackupException catch (error) {
      if (error.failure == GoogleBackupFailure.signInRequired) {
        state = _read(await _preferences(), failure: error.failure);
      }
      rethrow;
    }
  }

  Future<void> restore(FoundBackup found) async {
    final service = await ref.read(googleBackupServiceProvider.future);
    await service.restore(found);
  }

  Future<void> _backUp() async {
    final email = state.email;
    if (email == null) return;
    final prefs = await _preferences();
    GoogleBackupFailure? failure;
    await prefs.setPending(false);
    try {
      final service = await ref.read(googleBackupServiceProvider.future);
      final saved =
          await service.backUp(email, deviceId: await prefs.deviceId());
      if (saved && prefs.email == email) {
        await prefs.setLastBackupAt(DateTime.now());
      }
    } catch (error) {
      failure = GoogleBackupFailure.from(error);
      await prefs.setPending(true);
    }
    state = _read(prefs, failure: prefs.email == email ? failure : null);
  }

  Future<GoogleBackupPreferences> _preferences() async =>
      GoogleBackupPreferences(await ref.read(sharedPreferencesProvider.future));

  GoogleBackupState _read(
    GoogleBackupPreferences prefs, {
    GoogleBackupFailure? failure,
  }) =>
      GoogleBackupState(
        email: prefs.email,
        lastBackupAt: prefs.lastBackupAt,
        automatic: prefs.automatic,
        failure: failure,
      );
}

@Riverpod(keepAlive: true)
Future<void> automaticBackup(Ref ref) async {
  if (!ref.watch(googleBackupAvailableProvider)) return;
  final isar = await ref.watch(isarProvider.future);
  await ref.watch(sharedPreferencesProvider.future);
  final notifier = ref.read(googleBackupNotifierProvider.notifier);
  final backup = AutomaticBackup(
    changes: BackupRepository(isar).watchChanges(),
    onChange: notifier.markChanged,
    isDue: () => notifier.isDue(DateTime.now()),
    backUp: notifier.backUp,
  );
  final lifecycle = AppLifecycleListener(onResume: backup.check);
  ref.listen(googleBackupNotifierProvider, (_, next) {
    if (next.failure == GoogleBackupFailure.offline) backup.retryLater();
  });
  ref.onDispose(() {
    lifecycle.dispose();
    backup.dispose();
  });
}
