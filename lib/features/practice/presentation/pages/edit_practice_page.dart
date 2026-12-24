import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/practice_goal.dart';
import '../../data/repositories/practice_repository.dart';
import '../widgets/delete_practice_dialog.dart';
import '../widgets/form/practice_form.dart';
import '../widgets/form/practice_form_values.dart';

class EditPracticePage extends StatelessWidget {
  final PracticeGoal goal;
  final PracticeRepository repository;

  const EditPracticePage({
    super.key,
    required this.goal,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return PracticeForm(
      initial: goal,
      title: s.editPractice,
      submitLabel: s.save,
      onSubmit: (values) => _save(context, values),
      footer: _DeleteButton(onPressed: () => _delete(context)),
    );
  }

  Future<void> _save(BuildContext context, PracticeFormValues values) async {
    values.applyTo(goal);
    await repository.updateGoal(goal);
    if (context.mounted) Navigator.pop(context);
  }

  Future<void> _delete(BuildContext context) async {
    if (!await confirmPracticeDeletion(context)) return;
    await repository.deleteGoal(goal.id);
    if (!context.mounted) return;
    Navigator.of(context)
      ..pop()
      ..pop();
  }
}

class _DeleteButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _DeleteButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.maroon,
        side: const BorderSide(color: AppColors.maroon, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      icon: const Icon(Icons.delete_outline, size: 16),
      label: Text(
        S.of(context).delete,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 2,
        ),
      ),
    );
  }
}
