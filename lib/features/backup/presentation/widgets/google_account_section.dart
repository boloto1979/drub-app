import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/option_row.dart';
import '../../data/google/google_backup_failure.dart';
import '../../providers/google_backup_state.dart';
import '../backup_texts.dart';
import 'google_button.dart';

class GoogleAccountSection extends StatelessWidget {
  final GoogleBackupState backup;
  final VoidCallback onBackUp;
  final VoidCallback onReconnect;
  final VoidCallback onRestore;
  final VoidCallback onDisconnect;
  final ValueChanged<bool> onAutomaticChanged;

  const GoogleAccountSection({
    super.key,
    required this.backup,
    required this.onBackUp,
    required this.onReconnect,
    required this.onRestore,
    required this.onDisconnect,
    required this.onAutomaticChanged,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    const divider = Divider(
      height: 1,
      indent: 24,
      endIndent: 24,
      color: AppColors.lightDivider,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Status(backup: backup),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          child: switch (backup.failure) {
            GoogleBackupFailure.signInRequired =>
              GoogleButton(onPressed: onReconnect),
            GoogleBackupFailure.offline =>
              PrimaryButton(label: s.backUpNow, onPressed: null),
            _ => PrimaryButton(label: s.backUpNow, onPressed: onBackUp),
          },
        ),
        MergeSemantics(
          child: OptionRow(
            title: s.automaticBackup,
            subtitle: s.automaticBackupHint,
            onTap: () => onAutomaticChanged(!backup.automatic),
            trailing: Switch(
              value: backup.automatic,
              onChanged: onAutomaticChanged,
              activeTrackColor: AppColors.maroon,
            ),
          ),
        ),
        divider,
        OptionRow(title: s.restoreFromGoogle, onTap: onRestore),
        divider,
        OptionRow(
          title: s.disconnectAccount,
          color: AppColors.maroon,
          trailing: null,
          onTap: onDisconnect,
        ),
      ],
    );
  }
}

class _Status extends StatelessWidget {
  final GoogleBackupState backup;

  const _Status({required this.backup});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final last = backup.lastBackupAt;
    final failure = backup.failure;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.lastBackup, style: AppText.body()),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              last == null
                  ? s.noBackupYet
                  : toBeginningOfSentenceCase(s.moment(last), s.localeName),
              style: AppText.figure(
                size: 40,
                color: AppColors.lightTextPrimary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            failure == null
                ? s.savedInDriveOf(backup.email!)
                : s.backupFailure(failure),
            style: failure == null
                ? AppText.body()
                : AppText.body(color: AppColors.lightTextPrimary),
          ),
        ],
      ),
    );
  }
}
