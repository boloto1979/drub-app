import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/providers/locale_provider.dart';
import '../../../../shared/widgets/option_row.dart';
import '../../../../shared/widgets/page_bar.dart';
import '../../../backup/presentation/pages/backup_page.dart';
import '../../../practice/presentation/pages/manage_groups_page.dart';
import '../widgets/contribute_card.dart';
import '../widgets/language_sheet.dart';

const _stripeUrl = 'https://buy.stripe.com/PLACEHOLDER';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final followsPhone = ref.watch(localeNotifierProvider) == null;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: PageBar(s.navSettings),
      bottomNavigationBar: ContributeCard(onTap: _openStripe),
      body: ListView(
        children: [
          SectionLabel(s.language),
          OptionRow(
            icon: Icons.language_outlined,
            title: s.languageName,
            subtitle: followsPhone ? s.sameAsPhone : null,
            onTap: () => showLanguageSheet(context),
          ),
          SectionLabel(s.groups),
          OptionRow(
            icon: Icons.folder_outlined,
            title: s.manageGroups,
            onTap: () => _open(context, const ManageGroupsPage()),
          ),
          SectionLabel(s.backup),
          OptionRow(
            icon: Icons.backup_outlined,
            title: s.exportAndImport,
            onTap: () => _open(context, const BackupPage()),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget page) => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => page),
      );

  Future<void> _openStripe() async {
    final uri = Uri.parse(_stripeUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
