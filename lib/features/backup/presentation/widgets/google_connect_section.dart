import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_text.dart';
import 'google_button.dart';

class GoogleConnectSection extends StatelessWidget {
  final VoidCallback onConnect;

  const GoogleConnectSection({super.key, required this.onConnect});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.googleTitle, style: AppText.title(size: 36)),
          const SizedBox(height: 16),
          Text(s.googleMessage, style: AppText.body()),
          const SizedBox(height: 28),
          GoogleButton(onPressed: onConnect),
        ],
      ),
    );
  }
}
