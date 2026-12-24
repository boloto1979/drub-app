import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../shared/widgets/option_row.dart';

class FileBackupSection extends StatelessWidget {
  final VoidCallback? onExport;
  final VoidCallback? onImport;

  const FileBackupSection({
    super.key,
    required this.onExport,
    required this.onImport,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(s.inFile),
        OptionRow(
          icon: Icons.upload_outlined,
          title: s.exportData,
          onTap: onExport,
        ),
        OptionRow(
          icon: Icons.download_outlined,
          title: s.importData,
          onTap: onImport,
        ),
      ],
    );
  }
}
