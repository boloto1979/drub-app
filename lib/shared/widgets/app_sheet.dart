import 'package:flutter/material.dart';

import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';

Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  String? message,
  required List<Widget> Function(BuildContext context) children,
}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.lightBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Handle(),
              const SizedBox(height: 24),
              Text(title, style: AppText.title()),
              if (message != null) ...[
                const SizedBox(height: 10),
                Text(message, style: AppText.body()),
                const SizedBox(height: 28),
              ] else
                const SizedBox(height: 12),
              ...children(context),
            ],
          ),
        ),
      ),
    );

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.lightDivider,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );
}
