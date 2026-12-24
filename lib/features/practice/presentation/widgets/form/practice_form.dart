import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../data/models/practice_goal.dart';
import '../../../data/models/practice_group.dart';
import '../../../providers/practice_providers.dart';
import 'form_fields.dart';
import 'group_picker_sheet.dart';
import 'practice_form_values.dart';
import 'practice_image_field.dart';

class PracticeForm extends ConsumerStatefulWidget {
  final PracticeGoal? initial;
  final String title;
  final String submitLabel;
  final Future<void> Function(PracticeFormValues values) onSubmit;
  final Widget? footer;

  const PracticeForm({
    super.key,
    this.initial,
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    this.footer,
  });

  @override
  ConsumerState<PracticeForm> createState() => _PracticeFormState();
}

class _PracticeFormState extends ConsumerState<PracticeForm> {
  static const _maxPlanningDays = 365 * 10;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _target;
  late final TextEditingController _current;
  late final TextEditingController _daily;
  late final TextEditingController _mala;

  String? _imagePath;
  int? _groupId;
  DateTime? _completionDate;
  bool _saving = false;
  bool _settingDailyFromDate = false;

  bool get _isEditing => widget.initial != null;

  int get _targetCount =>
      int.tryParse(_target.text.trim()) ?? widget.initial?.targetCount ?? 0;

  int get _currentCount =>
      int.tryParse(_current.text.trim()) ?? widget.initial?.currentCount ?? 0;

  int get _remaining => (_targetCount - _currentCount).clamp(0, _targetCount);

  @override
  void initState() {
    super.initState();
    final goal = widget.initial;
    _name = TextEditingController(text: goal?.practiceName);
    _target = TextEditingController(text: goal?.targetCount.toString());
    _current = TextEditingController(text: goal?.currentCount.toString());
    _daily = TextEditingController(text: goal?.dailyGoal?.toString());
    _mala = TextEditingController(
      text: '${goal?.malaSize ?? MalaSizeField.defaultSize}',
    );
    _imagePath = goal?.imagePath;
    _groupId = goal?.groupId;
    _completionDate = goal?.estimatedCompletionDate;
    for (final controller in [_target, _current, _daily]) {
      controller.addListener(_updateCompletionDate);
    }
  }

  @override
  void dispose() {
    for (final controller in [_name, _target, _current, _daily, _mala]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _updateCompletionDate() {
    if (_settingDailyFromDate) return;
    final daily = int.tryParse(_daily.text) ?? 0;
    final remaining = _remaining;
    setState(() {
      _completionDate = daily > 0 && remaining > 0
          ? DateTime.now().add(Duration(days: (remaining / daily).ceil()))
          : null;
    });
  }

  Future<void> _pickCompletionDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _completionDate ?? now.add(const Duration(days: 30)),
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: _maxPlanningDays)),
    );
    if (picked == null || !mounted) return;
    final days = picked.difference(now).inDays;
    if (days > 0 && _remaining > 0) {
      _settingDailyFromDate = true;
      _daily.text = (_remaining / days).ceil().toString();
      _settingDailyFromDate = false;
    }
    setState(() => _completionDate = picked);
  }

  Future<void> _pickGroup(List<PracticeGroup> groups) async {
    final choice = await showGroupPicker(
      context,
      groups: groups,
      selectedId: _groupId,
    );
    if (choice == null || !mounted) return;
    setState(() => _groupId = choice.groupId);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await widget.onSubmit(PracticeFormValues(
      name: _name.text.trim(),
      targetCount: _targetCount,
      currentCount: _currentCount,
      malaSize: int.tryParse(_mala.text.trim()) ?? MalaSizeField.defaultSize,
      dailyGoal: int.tryParse(_daily.text.trim()),
      imagePath: _imagePath,
      groupId: _groupId,
    ));
  }

  String _groupName(List<PracticeGroup> groups, S s) => groups
      .where((group) => group.id == _groupId)
      .map((group) => group.name)
      .followedBy([s.noGroup]).first;

  FormFieldValidator<String> _numberAtLeast(int min, S s) => (value) {
        final number = int.tryParse(value ?? '');
        return number == null || number < min ? s.fieldInvalidNumber : null;
      };

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final groups = ref.watch(practiceGroupsProvider).valueOrNull ?? [];
    final completionDate = _completionDate;
    const gap = SizedBox(height: 20);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: AppColors.maroon,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        title: Text(
          widget.title,
          style: GoogleFonts.cormorantGaramond(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w400,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            PracticeImageField(
              imagePath: _imagePath,
              height: _isEditing ? 180 : 120,
              onPicked: (path) => setState(() => _imagePath = path),
            ),
            const SizedBox(height: 28),
            LabeledField(
              label: s.practiceName,
              child: UnderlinedField(
                controller: _name,
                hint: 'e.g. Guru Yoga',
                validator: (value) => value == null || value.trim().isEmpty
                    ? s.fieldRequired
                    : null,
              ),
            ),
            gap,
            LabeledField(
              label: s.targetCount,
              child: UnderlinedField.number(
                controller: _target,
                hint: '100000',
                validator: _numberAtLeast(1, s),
              ),
            ),
            gap,
            LabeledField(
              label: _isEditing ? s.currentCount : s.initialCount,
              child: UnderlinedField.number(
                controller: _current,
                hint: '0',
                validator: _isEditing ? _numberAtLeast(0, s) : null,
              ),
            ),
            gap,
            LabeledField(
              label: s.dailyGoal,
              child: UnderlinedField.number(controller: _daily, hint: '1000'),
            ),
            gap,
            LabeledField(
              label: s.scheduledCompletion,
              child: PickerField(
                value: completionDate == null
                    ? '—'
                    : DateFormat('dd/MM/yyyy').format(completionDate),
                icon: Icons.calendar_today_outlined,
                onTap: _pickCompletionDate,
              ),
            ),
            gap,
            LabeledField(
              label: s.malaSize,
              child: MalaSizeField(controller: _mala),
            ),
            gap,
            LabeledField(
              label: s.group,
              child: PickerField(
                value: _groupName(groups, s),
                icon: Icons.expand_more,
                onTap: () => _pickGroup(groups),
              ),
            ),
            SizedBox(height: _isEditing ? 48 : 40),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.maroon,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _saving ? null : _submit,
              child: Text(
                _saving ? s.saving : widget.submitLabel,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                  fontSize: 11,
                ),
              ),
            ),
            if (widget.footer case final footer?) ...[
              const SizedBox(height: 12),
              footer,
            ],
          ],
        ),
      ),
    );
  }
}
