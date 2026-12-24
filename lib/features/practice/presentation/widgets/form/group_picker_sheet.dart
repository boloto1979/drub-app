import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../data/models/practice_group.dart';

typedef GroupChoice = ({int? groupId});

Future<GroupChoice?> showGroupPicker(
  BuildContext context, {
  required List<PracticeGroup> groups,
  required int? selectedId,
}) =>
    showModalBottomSheet<GroupChoice>(
      context: context,
      backgroundColor: AppColors.lightBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (_) => _GroupPickerSheet(groups: groups, selectedId: selectedId),
    );

class _GroupPickerSheet extends StatelessWidget {
  final List<PracticeGroup> groups;
  final int? selectedId;

  const _GroupPickerSheet({required this.groups, required this.selectedId});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 32,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.lightDivider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 8),
          _option(context, null, S.of(context).noGroup),
          for (final group in groups) _option(context, group.id, group.name),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _option(BuildContext context, int? groupId, String name) => ListTile(
        title: Text(name, style: GoogleFonts.poppins(fontSize: 13)),
        trailing: groupId == selectedId
            ? const Icon(Icons.check, color: AppColors.maroon, size: 18)
            : null,
        onTap: () => Navigator.pop(context, (groupId: groupId)),
      );
}
