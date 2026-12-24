import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../shared/widgets/app_snack.dart';
import '../data/google/google_backup_failure.dart';
import '../providers/google_backup_provider.dart';
import 'backup_texts.dart';
import 'pages/found_backup_page.dart';

Future<bool> connectAndRestore(
  BuildContext context,
  WidgetRef ref, {
  bool reportNothingFound = false,
}) =>
    _report(context, () async {
      final notifier = ref.read(googleBackupNotifierProvider.notifier);
      if (!await notifier.connect() || !context.mounted) return false;
      final restored = await _offerRestore(
        context,
        ref,
        nothingFound:
            reportNothingFound ? S.of(context).noBackupInAccount : null,
      );
      await notifier.backUp();
      return restored;
    });

Future<bool> restoreFromGoogle(BuildContext context, WidgetRef ref) => _report(
      context,
      () => _offerRestore(
        context,
        ref,
        nothingFound: S.of(context).nothingToRestore,
      ),
    );

Future<bool> _offerRestore(
  BuildContext context,
  WidgetRef ref, {
  required String? nothingFound,
}) async {
  final notifier = ref.read(googleBackupNotifierProvider.notifier);
  final found = await notifier.find();
  if (!context.mounted) return false;
  if (found == null) {
    if (nothingFound != null) showAppSnack(context, nothingFound);
    return false;
  }
  final accepted = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => FoundBackupPage(found: found)),
  );
  if (accepted != true) return false;
  await notifier.restore(found);
  if (context.mounted) showAppSnack(context, S.of(context).importSuccess);
  return true;
}

Future<bool> _report(
  BuildContext context,
  Future<bool> Function() action,
) async {
  try {
    return await action();
  } catch (error) {
    if (context.mounted) {
      final s = S.of(context);
      final failure = GoogleBackupFailure.from(error);
      showAppSnack(
        context,
        failure == GoogleBackupFailure.offline
            ? s.noInternet
            : s.backupFailure(failure),
      );
    }
    return false;
  }
}
