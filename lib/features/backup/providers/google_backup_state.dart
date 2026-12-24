import '../data/google/google_backup_failure.dart';

class GoogleBackupState {
  const GoogleBackupState({
    this.email,
    this.lastBackupAt,
    this.automatic = true,
    this.failure,
  });

  final String? email;
  final DateTime? lastBackupAt;
  final bool automatic;
  final GoogleBackupFailure? failure;

  bool get connected => email != null;
}
