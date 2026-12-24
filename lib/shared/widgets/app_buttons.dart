import 'package:flutter/material.dart';

import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.background = AppColors.maroon,
    this.foreground = Colors.white,
  });

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: AppColors.lightSurfaceVariant,
          disabledForegroundColor: AppColors.lightTextSecondary,
          textStyle: AppText.button(color: foreground),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        child: Text(label, textAlign: TextAlign.center),
      );
}

class PlainButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  const PlainButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.maroon,
  });

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          foregroundColor: color,
          textStyle: AppText.button(color: color, weight: FontWeight.w500),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        child: Text(label, textAlign: TextAlign.center),
      );
}
