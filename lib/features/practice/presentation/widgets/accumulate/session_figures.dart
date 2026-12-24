import 'package:flutter/material.dart';

import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/theme/app_text.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../accumulation_session.dart';
import 'today_row.dart';

class SessionFigures extends StatelessWidget {
  final AccumulationSession session;
  final VoidCallback onTypeCount;
  final VoidCallback onUndo;

  const SessionFigures({
    super.key,
    required this.session,
    required this.onTypeCount,
    required this.onUndo,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final goal = session.goal;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    s.number(session.count),
                    textScaler: TextScaler.noScaling,
                    style: AppText.figure(
                      size: 68,
                      color: AppColors.lightTextPrimary,
                    ).copyWith(height: 1.06),
                  ),
                ),
              ),
              IconButton(
                onPressed: onTypeCount,
                tooltip: s.typeCount,
                color: AppColors.goldDim,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          Text(
            s.repetitionsNow,
            style: AppText.row(
              color: AppColors.lightTextSecondary,
              weight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: goal.progressPercent,
            backgroundColor: AppColors.lightSurfaceVariant,
            valueColor: const AlwaysStoppedAnimation(AppColors.maroon),
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
          ),
          const SizedBox(height: 6),
          Text(
            s.totalOf(s.number(goal.currentCount), s.number(goal.targetCount)),
            textAlign: TextAlign.end,
            style: AppText.body().copyWith(height: 1.5),
          ),
          const SizedBox(height: 8),
          TodayRow(session: session, onUndo: onUndo),
        ],
      ),
    );
  }
}
