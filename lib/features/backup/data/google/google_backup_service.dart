import '../../../practice/data/models/practice_goal.dart';
import '../../../practice/data/practice_image_store.dart';
import '../backup_codec.dart';
import '../backup_repository.dart';
import 'drive_backup_store.dart';
import 'found_backup.dart';
import 'google_auth.dart';
import 'google_backup_failure.dart';

class GoogleBackupService {
  GoogleBackupService(
    this._auth,
    this._repository, {
    Future<PracticeImageStore> Function() openImages = PracticeImageStore.open,
  }) : _openImages = openImages;

  static const _timeLimit = Duration(minutes: 1);

  final GoogleAuth _auth;
  final BackupRepository _repository;
  final Future<PracticeImageStore> Function() _openImages;

  Future<bool> backUp(String email, {required String deviceId}) async {
    final backup = await _repository.build(includeImages: false);
    if (BackupCodec.list(backup, 'goals').isEmpty) return false;
    await _onDrive(
      email,
      (drive) => drive.save('drub_$deviceId.json', backup),
    );
    return true;
  }

  Future<FoundBackup?> find(String email) async {
    final saved = await _onDrive(email, (drive) => drive.readNewestFirst());
    final backups = saved.map(BackupCodec.upgrade).toList();
    final known = await _repository.practiceNames();
    final practices = <PracticeGoal>[];
    DateTime? savedAt;
    for (final backup in backups) {
      for (final json in BackupCodec.list(backup, 'goals')) {
        final practice = BackupCodec.goalFromJson(json);
        if (!known.add(practice.practiceName)) continue;
        practices.add(practice);
        savedAt ??= DateTime.parse(backup['exportedAt'] as String);
      }
    }
    if (savedAt == null) return null;
    return FoundBackup(
      backups: backups,
      practices: practices,
      savedAt: savedAt,
    );
  }

  Future<void> restore(FoundBackup found) async {
    final images = await _openImages();
    for (final backup in found.backups) {
      await _repository.restore(backup, images);
    }
  }

  Future<T> _onDrive<T>(
    String email,
    Future<T> Function(DriveBackupStore drive) action,
  ) async {
    try {
      return await _attempt(email, action);
    } catch (error) {
      final failure = GoogleBackupFailure.from(error);
      if (failure != GoogleBackupFailure.signInRequired) {
        throw GoogleBackupException(failure);
      }
    }
    try {
      return await _attempt(email, action, renew: true);
    } catch (error) {
      throw GoogleBackupException(GoogleBackupFailure.from(error));
    }
  }

  Future<T> _attempt<T>(
    String email,
    Future<T> Function(DriveBackupStore drive) action, {
    bool renew = false,
  }) async {
    final client = await _auth.clientFor(email, renew: renew);
    if (client == null) {
      throw const GoogleBackupException(GoogleBackupFailure.signInRequired);
    }
    try {
      return await action(DriveBackupStore(client)).timeout(_timeLimit);
    } finally {
      client.close();
    }
  }
}
