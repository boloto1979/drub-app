import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_theme.dart';

Future<bool> confirmPracticeDeletion(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => const _DeletePracticeDialog(),
  );
  return confirmed ?? false;
}

class _DeletePracticeDialog extends StatelessWidget {
  const _DeletePracticeDialog();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      backgroundColor: AppColors.lightBackground,
      title: Text(s.deleteConfirmTitle, style: textTheme.titleLarge),
      content: Text(s.deleteConfirmMessage, style: textTheme.bodyMedium),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(
            s.cancel,
            style: AppText.action(color: AppColors.lightTextSecondary),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            s.confirm,
            style: AppText.action(color: AppColors.maroon),
          ),
        ),
      ],
    );
  }
}
