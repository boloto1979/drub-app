import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../shared/widgets/app_snack.dart';
import '../data/file_backup_service.dart';
import '../providers/backup_providers.dart';

Future<void> exportToFile(BuildContext context, WidgetRef ref) async {
  String? message;
  final s = S.of(context);
  try {
    final service = await ref.read(fileBackupServiceProvider.future);
    final result = await service.exportBackup();
    if (result == ExportResult.saved) message = s.exportSaved;
  } catch (_) {
    message = s.exportError;
  }
  if (context.mounted && message != null) showAppSnack(context, message);
}

Future<bool> importFromFile(BuildContext context, WidgetRef ref) async {
  final s = S.of(context);
  ImportResult result;
  try {
    final service = await ref.read(fileBackupServiceProvider.future);
    result = await service.importBackup();
  } catch (_) {
    result = ImportResult.error;
  }
  final message = switch (result) {
    ImportResult.success => s.importSuccess,
    ImportResult.cancelled => null,
    ImportResult.versionMismatch => s.importVersionError,
    ImportResult.error => s.importError,
  };
  if (context.mounted && message != null) showAppSnack(context, message);
  return result == ImportResult.success;
}
