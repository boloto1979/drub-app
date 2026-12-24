import 'package:flutter/material.dart';

import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';

class SectionLabel extends StatelessWidget {
  final String text;

  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 4),
        child: Text(text, style: AppText.caption(weight: FontWeight.w600)),
      );
}

class OptionRow extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String? subtitle;
  final Color color;
  final Widget? trailing;
  final VoidCallback? onTap;

  const OptionRow({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.color = AppColors.lightTextPrimary,
    this.trailing = const Icon(
      Icons.chevron_right,
      color: AppColors.lightTextSecondary,
      size: 20,
    ),
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: AppColors.maroon, size: 22),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: AppText.row(color: color)),
                      if (subtitle != null)
                        Text(subtitle!, style: AppText.caption()),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 16),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      );
}
