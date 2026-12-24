import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_sheet.dart';
import '../../../../shared/widgets/busy_overlay.dart';
import '../../../../shared/widgets/page_bar.dart';
import '../file_backup_actions.dart';
import '../widgets/file_backup_section.dart';

class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.lightBackground,
        appBar: PageBar(S.of(context).backup),
        body: BusyOverlay(
          busy: _busy,
          child: ListView(
            children: [
              FileBackupSection(
                onExport: () => _run(() => exportToFile(context, ref)),
                onImport: _import,
              ),
            ],
          ),
        ),
      );

  Future<void> _import() async {
    final s = S.of(context);
    final confirmed = await showAppSheet<bool>(
      context,
      title: s.importConfirmTitle,
      message: s.importConfirmMessage,
      children: (context) => [
        PrimaryButton(
          label: s.chooseFile,
          onPressed: () => Navigator.pop(context, true),
        ),
        const SizedBox(height: 8),
        PlainButton(
          label: s.notNow,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
    if (confirmed != true || !mounted) return;
    await _run(() => importFromFile(context, ref));
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    await action();
    if (mounted) setState(() => _busy = false);
  }
}
