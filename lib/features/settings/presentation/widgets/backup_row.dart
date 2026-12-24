import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../shared/widgets/option_row.dart';
import '../../../backup/data/google/google_backup_failure.dart';
import '../../../backup/presentation/backup_texts.dart';
import '../../../backup/providers/google_backup_provider.dart';
import '../../../backup/providers/google_backup_state.dart';

class BackupRow extends ConsumerWidget {
  final VoidCallback onTap;

  const BackupRow({super.key, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final hasGoogle = ref.watch(googleBackupAvailableProvider);
    return OptionRow(
      icon: Icons.backup_outlined,
      title: hasGoogle ? 'Google Drive' : s.exportAndImport,
      subtitle: hasGoogle
          ? _status(s, ref.watch(googleBackupNotifierProvider))
          : null,
      onTap: onTap,
    );
  }

  String _status(S s, GoogleBackupState backup) {
    if (!backup.connected) return s.notConnected;
    if (backup.failure == GoogleBackupFailure.signInRequired) {
      return s.signInAgain;
    }
    final last = backup.lastBackupAt;
    return last == null ? s.noBackupYet : s.lastBackupWas(s.moment(last));
  }
}
