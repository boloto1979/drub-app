import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/providers/locale_provider.dart';
import '../../../../shared/widgets/option_row.dart';
import '../../../../shared/widgets/page_bar.dart';
import '../../../backup/presentation/pages/backup_page.dart';
import '../../../practice/presentation/pages/manage_groups_page.dart';
import '../../../practice/providers/count_vibration_provider.dart';
import '../../../privacy/presentation/pages/privacy_page.dart';
import '../widgets/backup_row.dart';
import '../widgets/language_sheet.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final followsPhone = ref.watch(localeNotifierProvider) == null;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: PageBar(s.navSettings),
      body: ListView(
        children: [
          SectionLabel(s.language),
          OptionRow(
            icon: Icons.language_outlined,
            title: s.languageName,
            subtitle: followsPhone ? s.sameAsPhone : null,
            onTap: () => showLanguageSheet(context),
          ),
          SectionLabel(s.counting),
          SwitchRow(
            icon: Icons.vibration,
            title: s.vibrateOnCount,
            subtitle: s.vibrateOnCountHint,
            value: ref.watch(vibrateOnCountProvider),
            onChanged: ref.read(vibrateOnCountProvider.notifier).change,
          ),
          SectionLabel(s.groups),
          OptionRow(
            icon: Icons.folder_outlined,
            title: s.manageGroups,
            onTap: () => _open(context, const ManageGroupsPage()),
          ),
          SectionLabel(s.backup),
          BackupRow(onTap: () => _open(context, const BackupPage())),
          SectionLabel(s.about),
          OptionRow(
            icon: Icons.verified_user_outlined,
            title: s.privacy,
            subtitle: s.privacyHint,
            onTap: () => _open(context, const PrivacyPage()),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget page) => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => page),
      );
}
