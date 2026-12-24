import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../data/models/practice_goal.dart';
import '../../providers/practice_providers.dart';
import '../widgets/form/practice_form.dart';
import '../widgets/form/practice_form_values.dart';

class AddPracticePage extends ConsumerWidget {
  const AddPracticePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return PracticeForm(
      title: s.newPractice,
      submitLabel: s.addPractice,
      onSubmit: (values) => _add(context, ref, values),
    );
  }

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    PracticeFormValues values,
  ) async {
    final goal = PracticeGoal()..startedAt = DateTime.now();
    values.applyTo(goal);
    final repository = await ref.read(practiceRepositoryProvider.future);
    await repository.addGoal(goal);
    if (context.mounted) Navigator.pop(context);
  }
}
