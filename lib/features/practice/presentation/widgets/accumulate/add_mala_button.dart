import 'package:flutter/material.dart';

import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/theme/app_text.dart';
import '../../../../../core/theme/app_theme.dart';

class AddMalaButton extends StatelessWidget {
  static const _ring = Color(0xFFC08C95);
  static const _detail = Color(0xFFEBCFD3);

  final String label;
  final int malaSize;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  const AddMalaButton({
    super.key,
    required this.label,
    required this.malaSize,
    required this.borderRadius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Semantics(
          button: true,
          child: Material(
            color: AppColors.maroon,
            borderRadius: borderRadius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              enableFeedback: false,
              onTap: onTap,
              child: SafeArea(
                top: false,
                left: false,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _content(context),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _content(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _ring),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 18),
          Text(
            label,
            style: AppText.row(color: Colors.white, weight: FontWeight.w600)
                .copyWith(fontSize: 18),
          ),
          const SizedBox(height: 2),
          Text(
            S.of(context).malaRepetitions(malaSize),
            style: AppText.row(color: _detail, weight: FontWeight.w400),
          ),
        ],
      );
}
