import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/page_bar.dart';
import '../../privacy_policy.dart';
import '../open_email.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final sections = [
      (s.privacyStoredTitle, s.privacyStoredText),
      (s.privacyGoogleTitle, s.privacyGoogleText),
      (s.privacyPhoneTitle, s.privacyPhoneText),
      (s.privacyFileTitle, s.privacyFileText),
      (s.privacyDeleteTitle, s.privacyDeleteText),
      (s.privacyContactTitle, s.privacyContactText),
    ];

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: PageBar(s.privacy),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.privacyTitle, style: AppText.title()),
            const SizedBox(height: 12),
            Text(s.privacyIntro, style: AppText.body()),
            for (final (title, text) in sections)
              _Section(title: title, text: text),
            TextButton(
              onPressed: () => openEmail(context, PrivacyPolicy.contactEmail),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 48),
                padding: EdgeInsets.zero,
                foregroundColor: AppColors.maroon,
              ),
              child: Text(
                PrivacyPolicy.contactEmail,
                style: AppText.button(color: AppColors.maroon).copyWith(
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.maroon,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              s.updatedOn(s.date(PrivacyPolicy.updatedOn)),
              style: AppText.caption(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String text;

  const _Section({required this.title, required this.text});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: AppText.row(weight: FontWeight.w600)),
            ),
            const SizedBox(height: 4),
            Text(text, style: AppText.body()),
          ],
        ),
      );
}
