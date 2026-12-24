import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/practice_goal.dart';
import '../../data/repositories/practice_repository.dart';

class AccumulatePage extends StatefulWidget {
  final PracticeGoal goal;
  final PracticeRepository repository;
  const AccumulatePage({
    super.key,
    required this.goal,
    required this.repository,
  });

  @override
  State<AccumulatePage> createState() => _AccumulatePageState();
}

class _AccumulatePageState extends State<AccumulatePage> {
  int _sessionCount = 0;
  bool _saving = false;

  Future<void> _addMala() async {
    if (_saving) return;
    final toAdd = widget.goal.malaSize;
    setState(() {
      _sessionCount += toAdd;
      _saving = true;
    });
    await widget.repository.addAccumulation(widget.goal, toAdd);
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _editManually() async {
    final s = S.of(context);
    final ctrl = TextEditingController(
      text: _sessionCount > 0 ? _sessionCount.toString() : '',
    );

    final result = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.lightBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding: const EdgeInsets.fromLTRB(28, 16, 28, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 3,
                  decoration: BoxDecoration(
                    color: AppColors.lightDivider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Text(
                widget.goal.practiceName.toUpperCase(),
                style: GoogleFonts.poppins(
                  color: AppColors.lightTextMuted,
                  fontSize: 9,
                  letterSpacing: 2.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),

              TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                autofocus: true,
                textAlign: TextAlign.left,
                style: GoogleFonts.poppins(
                  fontSize: 56,
                  fontWeight: FontWeight.w300,
                  color: AppColors.lightTextPrimary,
                  height: 1.1,
                ),
                decoration: InputDecoration(
                  hintText: '0',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 56,
                    fontWeight: FontWeight.w300,
                    color: AppColors.lightTextMuted.withValues(alpha: 0.4),
                    height: 1.1,
                  ),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.lightDivider),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.maroon, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.only(bottom: 6),
                ),
              ),
              const SizedBox(height: 28),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.lightTextMuted,
                        side: const BorderSide(
                          color: AppColors.lightDivider,
                          width: 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        s.cancel,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        final n = int.tryParse(ctrl.text);
                        if (n != null && n >= 0) Navigator.pop(ctx, n);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.maroon,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'OK',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    ctrl.dispose();
    if (result == null || !mounted) return;
    final diff = result - _sessionCount;
    if (diff != 0) {
      setState(() => _saving = true);
      await widget.repository.setAccumulation(
        widget.goal,
        widget.goal.currentCount + diff,
      );
      if (mounted) {
        setState(() {
          _sessionCount = result;
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final numFmt = NumberFormat.decimalPattern();

    return Scaffold(
        backgroundColor: AppColors.lightBackground,
        appBar: AppBar(
          backgroundColor: AppColors.maroon,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            widget.goal.practiceName,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 20,
              color: Colors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            SizedBox(
              height: MediaQuery.orientationOf(context) == Orientation.landscape
                  ? 80
                  : 168,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  widget.goal.imagePath != null
                      ? Image.file(
                          File(widget.goal.imagePath!),
                          fit: BoxFit.cover,
                        )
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
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.22),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        numFmt.format(_sessionCount),
                        style: GoogleFonts.poppins(
                          fontSize: 68,
                          fontWeight: FontWeight.w300,
                          color: AppColors.lightTextPrimary,
                          height: 1,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _editManually,
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Icon(
                            Icons.more_horiz,
                            color: AppColors.goldDim,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s.accumulated.toUpperCase(),
                    style: GoogleFonts.poppins(
                      color: AppColors.lightTextMuted,
                      fontSize: 9,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  LinearProgressIndicator(
                    value: (widget.goal.currentCount / widget.goal.targetCount)
                        .clamp(0.0, 1.0),
                    backgroundColor: AppColors.lightSurfaceVariant,
                    valueColor:
                        const AlwaysStoppedAnimation(AppColors.maroon),
                    minHeight: 2,
                    borderRadius: BorderRadius.circular(1),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${numFmt.format(widget.goal.currentCount)} / ${numFmt.format(widget.goal.targetCount)}',
                    textAlign: TextAlign.end,
                    style: GoogleFonts.poppins(
                      color: AppColors.lightTextMuted,
                      fontSize: 9,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _addMala,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _saving
                        ? AppColors.maroon.withValues(alpha: 0.7)
                        : AppColors.maroon,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          Icons.add,
                          color: Colors.white.withValues(alpha: 0.65),
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        s.addMala.toUpperCase(),
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.80),
                          fontSize: 10,
                          letterSpacing: 2.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '· ${widget.goal.malaSize} ·',
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.35),
                          fontSize: 9,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
    );
  }
}
