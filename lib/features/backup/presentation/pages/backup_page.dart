import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/busy_overlay.dart';
import '../../../../shared/widgets/page_bar.dart';
import '../../providers/google_backup_provider.dart';
import '../file_backup_actions.dart';
import '../google_backup_actions.dart';
import '../widgets/backup_sheets.dart';
import '../widgets/file_backup_section.dart';
import '../widgets/google_account_section.dart';
import '../widgets/google_connect_section.dart';

class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  bool _busy = false;

  GoogleBackupNotifier get _google =>
      ref.read(googleBackupNotifierProvider.notifier);

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.lightBackground,
        appBar: PageBar(S.of(context).backup),
        body: BusyOverlay(
          busy: _busy,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              if (ref.watch(googleBackupAvailableProvider)) _googleSection(),
              FileBackupSection(
                onExport: () => _run(() => exportToFile(context, ref)),
                onImport: _import,
              ),
            ],
          ),
        ),
      );

  Widget _googleSection() {
    final backup = ref.watch(googleBackupNotifierProvider);
    if (!backup.connected) return GoogleConnectSection(onConnect: _connect);
    return GoogleAccountSection(
      backup: backup,
      onBackUp: () => _run(_google.backUp),
      onReconnect: _connect,
      onRestore: () => _run(() => restoreFromGoogle(context, ref)),
      onDisconnect: _disconnect,
      onAutomaticChanged: _google.setAutomatic,
    );
  }

  Future<void> _connect() => _run(() => connectAndRestore(context, ref));

  Future<void> _disconnect() async {
    if (!await confirmDisconnect(context) || !mounted) return;
    await _run(_google.disconnect);
  }

  Future<void> _import() async {
    if (!await confirmFileImport(context) || !mounted) return;
    await _run(() => importFromFile(context, ref));
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
