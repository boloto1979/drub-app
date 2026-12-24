import 'package:flutter/material.dart';

import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/theme/app_text.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../accumulation_session.dart';

class TodayRow extends StatelessWidget {
  final AccumulationSession session;
  final VoidCallback onUndo;

  const TodayRow({super.key, required this.session, required this.onUndo});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: session.dailyGoalMet
                  ? const _GoalMet()
                  : _TodayCount(session: session),
            ),
            if (session.canUndo) ...[
              const SizedBox(width: 12),
              _UndoButton(onPressed: onUndo),
            ],
          ],
        ),
      );
}

class _TodayCount extends StatelessWidget {
  final AccumulationSession session;

  const _TodayCount({required this.session});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final count = s.number(session.today);
    final daily = session.dailyGoal;
    final text =
        daily == null ? s.todayCount(count) : s.todayOfGoal(count, s.number(daily));
    final start = text.indexOf(count);
    final end = start + count.length;

    return Text.rich(
      TextSpan(
        style: AppText.row(
          color: AppColors.lightTextSecondary,
          weight: FontWeight.w400,
        ),
        children: [
          TextSpan(text: text.substring(0, start)),
          TextSpan(
            text: count,
            style: AppText.row(weight: FontWeight.w600),
          ),
          TextSpan(text: text.substring(end)),
        ],
      ),
    );
  }
}

class _GoalMet extends StatelessWidget {
  static const _color = Color(0xFF7A5B1E);

  const _GoalMet();

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Row(
          children: [
            const Icon(Icons.check, color: _color, size: 20),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                S.of(context).dailyGoalMet,
                style: AppText.row(color: _color, weight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
}

class _UndoButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _UndoButton({required this.onPressed});

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.fromLTRB(14, 0, 18, 0),
          foregroundColor: AppColors.maroon,
          side: const BorderSide(color: AppColors.maroon),
          shape: const StadiumBorder(),
        ),
        icon: const Icon(Icons.undo, size: 20),
        label: Text(
          S.of(context).undo,
          style: AppText.row(color: AppColors.maroon, weight: FontWeight.w600),
        ),
      );
}
