import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/providers/onboarding_provider.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/busy_overlay.dart';
import '../../../backup/presentation/file_backup_actions.dart';
import '../../../backup/presentation/google_backup_actions.dart';
import '../../../backup/presentation/widgets/backup_sheets.dart';
import '../../../backup/providers/google_backup_provider.dart';
import '../widgets/mantra_band.dart';

class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.maroon,
        body: BusyOverlay(
          busy: _busy,
          child: SafeArea(
            child: Column(
              children: [
                const Expanded(child: _Opening()),
                _Actions(onStart: _start, onRestore: _restore),
              ],
            ),
          ),
        ),
      );

  Future<void> _start() =>
      ref.read(onboardingNotifierProvider.notifier).complete();

  Future<void> _restore() async {
    if (_busy) return;
    final source = ref.read(googleBackupAvailableProvider)
        ? await askBackupSource(context)
        : BackupSource.file;
    if (source == null || !mounted) return;
    setState(() => _busy = true);
    final restored = source == BackupSource.google
        ? await connectAndRestore(context, ref, reportNothingFound: true)
        : await importFromFile(context, ref);
    if (!mounted) return;
    setState(() => _busy = false);
    if (restored) await _start();
  }
}

class _Opening extends StatelessWidget {
  const _Opening();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          reverse: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [MantraBand(), _Message()],
            ),
          ),
        ),
      );
}

class _Message extends StatelessWidget {
  const _Message();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 44),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'སྒྲུབ།',
              style: TextStyle(
                color: AppColors.goldLight,
                fontSize: 76,
                height: 1.58,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              S.of(context).welcomeTitle,
              style: AppText.title(
                size: 36,
                color: AppColors.lightBackground,
                weight: FontWeight.w400,
              ),
            ),
          ],
        ),
      );
}

class _Actions extends StatelessWidget {
  final VoidCallback onStart;
  final VoidCallback onRestore;

  const _Actions({required this.onStart, required this.onRestore});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
      child: Column(
        children: [
          PrimaryButton(
            label: s.start,
            onPressed: onStart,
            background: AppColors.lightBackground,
            foreground: AppColors.maroon,
          ),
          const SizedBox(height: 8),
          PlainButton(
            label: s.haveBackup,
            onPressed: onRestore,
            color: AppColors.lightBackground,
          ),
        ],
      ),
    );
  }
}
