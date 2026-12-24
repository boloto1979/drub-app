import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/practice_goal.dart';
import '../../data/repositories/practice_repository.dart';
import '../../providers/practice_providers.dart';
import 'accumulate_page.dart';
import 'edit_practice_page.dart';

class PracticeDetailPage extends StatelessWidget {
  final PracticeGoal goal;
  final PracticeRepository repository;

  const PracticeDetailPage({
    super.key,
    required this.goal,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PracticeGoal?>(
      stream: repository.watchGoal(goal.id),
      builder: (context, snapshot) {
        final liveGoal = snapshot.data ?? goal;
        return _buildScaffold(context, liveGoal);
      },
    );
  }

  Widget _buildScaffold(BuildContext context, PracticeGoal goal) {
    final s = S.of(context);
    final fmt = DateFormat('dd/MM/yyyy');
    final numFmt = NumberFormat.decimalPattern();
    final hasImage = goal.imagePath != null;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.lightBackground,
          border: Border(top: BorderSide(color: AppColors.lightDivider)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.maroon,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () => _showAccumulateSheet(context, goal),
                    child: Text(
                      s.accumulate,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          EditPracticePage(goal: goal, repository: repository),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.maroon,
                    side: const BorderSide(color: AppColors.maroon, width: 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                  child: Text(
                    s.edit,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            stretch: true,
            automaticallyImplyLeading: true,
            backgroundColor: AppColors.maroon,
            foregroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.white),
            title: null,
            actions: const [],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                goal.practiceName,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
              titlePadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedTitleScale: 1.4,
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  hasImage
                      ? Image.file(File(goal.imagePath!), fit: BoxFit.cover)
                      : Image.asset(
                          'assets/images/gura-placeholder.png',
                          fit: BoxFit.cover,
                        ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.2),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.55),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _CountRow(
                  label: s.requiredReps,
                  value: numFmt.format(goal.targetCount),
                ),
                const SizedBox(height: 4),
                _CountRow(
                  label: s.completedReps,
                  value: numFmt.format(goal.currentCount),
                  highlight: true,
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: goal.progressPercent,
                  backgroundColor: AppColors.lightSurfaceVariant,
                  valueColor: const AlwaysStoppedAnimation(AppColors.goldDim),
                  minHeight: 3,
                  borderRadius: BorderRadius.circular(2),
                ),
                const SizedBox(height: 28),
                const Divider(color: AppColors.lightDivider),
                const SizedBox(height: 20),
                _StatRow(label: s.started, value: fmt.format(goal.startedAt)),
                if (goal.lastAccumulatedAt != null)
                  _StatRow(
                    label: s.lastPractice,
                    value: fmt.format(goal.lastAccumulatedAt!),
                  ),
                _LastAccumulationRow(goalId: goal.id),
                if (goal.dailyGoal != null && goal.dailyGoal! > 0) ...[
                  _StatRow(
                    label: s.daily,
                    value: numFmt.format(goal.dailyGoal!),
                  ),
                  if (goal.estimatedCompletionDate != null)
                    _StatRow(
                      label: s.estCompletion,
                      value: fmt.format(goal.estimatedCompletionDate!),
                    ),
                ],
                if (goal.remaining > 0)
                  _StatRow(
                    label: s.remaining,
                    value: numFmt.format(goal.remaining),
                  ),
                if (goal.completedAt != null)
                  _StatRow(
                    label: s.completed,
                    value: fmt.format(goal.completedAt!),
                  ),
                _StatRow(
                  label: s.mala,
                  value: goal.malaSize.toString(),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _showAccumulateSheet(BuildContext context, PracticeGoal liveGoal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AccumulatePage(goal: liveGoal, repository: repository),
      ),
    );
  }
}

class _LastAccumulationRow extends ConsumerWidget {
  final int goalId;

  const _LastAccumulationRow({required this.goalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(lastDayCountProvider(goalId)).valueOrNull;
    if (count == null) return const SizedBox.shrink();
    return _StatRow(
      label: S.of(context).lastAccumulation,
      value: NumberFormat.decimalPattern().format(count),
    );
  }
}

class _CountRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _CountRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: AppColors.lightTextMuted,
            fontSize: 11,
            letterSpacing: 1.5,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: highlight ? AppColors.lightTextPrimary : AppColors.lightTextMuted,
            fontWeight: highlight ? FontWeight.w500 : FontWeight.w300,
            fontSize: 28,
          ),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              color: AppColors.lightTextSecondary,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: AppColors.lightTextPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
