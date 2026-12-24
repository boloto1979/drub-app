import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../practice/data/models/practice_goal.dart';
import '../../data/google/found_backup.dart';
import '../backup_texts.dart';

class FoundBackupPage extends StatelessWidget {
  final FoundBackup found;

  const FoundBackupPage({super.key, required this.found});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final practices = found.practices;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Summary(found: found),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              itemCount: practices.length,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, color: AppColors.lightDivider),
              itemBuilder: (_, i) => _PracticeRow(practice: practices[i]),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  PrimaryButton(
                    label: s.restorePractices(practices.length),
                    onPressed: () => Navigator.pop(context, true),
                  ),
                  const SizedBox(height: 8),
                  PlainButton(
                    label: s.notNow,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final FoundBackup found;

  const _Summary({required this.found});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ColoredBox(
      color: AppColors.maroon,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.backupFound,
                style: AppText.body(color: AppColors.lightBackground),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  s.number(found.total),
                  style: AppText.figure(size: 68, color: AppColors.goldLight),
                ),
              ),
              Text(
                s.repetitionsSaved(s.moment(found.savedAt)),
                style: AppText.body(color: AppColors.lightBackground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PracticeRow extends StatelessWidget {
  final PracticeGoal practice;

  const _PracticeRow({required this.practice});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          children: [
            Expanded(
              child: Text(
                practice.practiceName,
                style: AppText.title(size: 23),
              ),
            ),
            const SizedBox(width: 16),
            Text(
              S.of(context).number(practice.currentCount),
              style: AppText.row(),
            ),
          ],
        ),
      );
}
