import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_theme.dart';

class ContributeCard extends StatelessWidget {
  final VoidCallback onTap;

  const ContributeCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Material(
            color: AppColors.maroon,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                child: Row(
                  children: [
                    const Icon(
                      Icons.favorite_outline,
                      color: Colors.white,
                      size: 22,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        S.of(context).contributeLabel,
                        style: AppText.row(
                          color: Colors.white,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Icon(Icons.open_in_new, color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
