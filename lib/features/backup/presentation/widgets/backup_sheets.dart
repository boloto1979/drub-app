import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_sheet.dart';
import 'google_button.dart';

enum BackupSource { google, file }

Future<BackupSource?> askBackupSource(BuildContext context) {
  final s = S.of(context);
  return showAppSheet<BackupSource>(
    context,
    title: s.whereIsBackup,
    message: s.whereIsBackupHint,
    children: (context) => [
      GoogleButton(
        onPressed: () => Navigator.pop(context, BackupSource.google),
      ),
      const SizedBox(height: 12),
      PlainButton(
        label: s.chooseFile,
        onPressed: () => Navigator.pop(context, BackupSource.file),
      ),
    ],
  );
}

Future<bool> confirmFileImport(BuildContext context) {
  final s = S.of(context);
  return _confirm(
    context,
    title: s.importConfirmTitle,
    message: s.importConfirmMessage,
    accept: s.chooseFile,
    refuse: s.notNow,
  );
}

Future<bool> confirmDisconnect(BuildContext context) {
  final s = S.of(context);
  return _confirm(
    context,
    title: s.disconnectTitle,
    message: s.disconnectMessage,
    accept: s.disconnect,
    refuse: s.stayConnected,
  );
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String accept,
  required String refuse,
}) async {
  final accepted = await showAppSheet<bool>(
    context,
    title: title,
    message: message,
    children: (context) => [
      PrimaryButton(
        label: accept,
        onPressed: () => Navigator.pop(context, true),
      ),
      const SizedBox(height: 8),
      PlainButton(
        label: refuse,
        onPressed: () => Navigator.pop(context, false),
      ),
    ],
  );
  return accepted ?? false;
}
