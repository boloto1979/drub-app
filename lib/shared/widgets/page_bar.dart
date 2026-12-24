import 'package:flutter/material.dart';

import '../../core/theme/app_text.dart';
import '../../core/theme/app_theme.dart';

class PageBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const PageBar(this.title, {super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
        backgroundColor: AppColors.maroon,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        centerTitle: true,
        title: Text(
          title,
          style: AppText.title(
            size: 24,
            color: Colors.white,
            weight: FontWeight.w400,
          ),
        ),
      );
}
