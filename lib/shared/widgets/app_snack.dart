import 'package:flutter/material.dart';

import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';

void showAppSnack(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context)..clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message, style: AppText.caption().copyWith(color: Colors.white)),
      backgroundColor: AppColors.maroon,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
  );
}
