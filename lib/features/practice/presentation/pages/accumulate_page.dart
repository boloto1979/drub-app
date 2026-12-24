import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/keep_screen_on.dart';
import '../../../../shared/widgets/page_bar.dart';
import '../../data/models/practice_goal.dart';
import '../../data/repositories/practice_repository.dart';
import '../../providers/count_vibration_provider.dart';
import '../accumulation_session.dart';
import '../widgets/accumulate/add_mala_button.dart';
import '../widgets/accumulate/practice_cover.dart';
import '../widgets/accumulate/session_figures.dart';
import '../widgets/manual_count_sheet.dart';

class AccumulatePage extends ConsumerStatefulWidget {
  final PracticeGoal goal;
  final PracticeRepository repository;

  const AccumulatePage({
    super.key,
    required this.goal,
    required this.repository,
  });

  @override
  ConsumerState<AccumulatePage> createState() => _AccumulatePageState();
}

class _AccumulatePageState extends ConsumerState<AccumulatePage> {
  late final _session = AccumulationSession(widget.repository, widget.goal);

  @override
  void initState() {
    super.initState();
    unawaited(_session.load());
  }

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  Future<void> _addMala() async {
    final goalJustMet = await _session.addMala();
    if (!mounted || !ref.read(vibrateOnCountProvider)) return;
    final vibration = ref.read(countVibrationProvider);
    await (goalJustMet ? vibration.dailyGoalMet() : vibration.mala());
  }

  Future<void> _typeCount() async {
    final count = await showManualCountSheet(
      context,
      practiceName: widget.goal.practiceName,
      initialCount: _session.count,
    );
    if (count == null) return;
    final goalJustMet = await _session.replaceCount(count);
    if (!mounted || !goalJustMet || !ref.read(vibrateOnCountProvider)) return;
    await ref.read(countVibrationProvider).dailyGoalMet();
  }

  @override
  Widget build(BuildContext context) => KeepScreenOn(
        child: Scaffold(
          backgroundColor: AppColors.lightBackground,
          appBar: PageBar(widget.goal.practiceName),
          body: ListenableBuilder(
            listenable: _session,
            builder: (context, _) => LayoutBuilder(
              builder: (context, constraints) =>
                  constraints.maxWidth > constraints.maxHeight
                      ? _wide()
                      : _tall(constraints.maxHeight),
            ),
          ),
        ),
      );

  Widget _tall(double height) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: (height * 0.215).clamp(0, 168),
            child: PracticeCover(imagePath: widget.goal.imagePath),
          ),
          _figures(),
          Expanded(
            child: _addButton(
              const BorderRadius.vertical(top: Radius.circular(12)),
            ),
          ),
        ],
      );

  Widget _wide() => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SafeArea(
              right: false,
              child: SingleChildScrollView(child: _figures()),
            ),
          ),
          Expanded(
            child: _addButton(
              const BorderRadius.horizontal(left: Radius.circular(12)),
            ),
          ),
        ],
      );

  Widget _figures() => SessionFigures(
        session: _session,
        onTypeCount: _typeCount,
        onUndo: _session.undo,
      );

  Widget _addButton(BorderRadius borderRadius) => AddMalaButton(
        label: S.of(context).addMala,
        malaSize: widget.goal.malaSize,
        borderRadius: borderRadius,
        onTap: _addMala,
      );
}
