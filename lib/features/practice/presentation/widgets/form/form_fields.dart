import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../core/theme/app_theme.dart';

class LabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const LabeledField({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: AppColors.goldDim,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class UnderlinedField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final FormFieldValidator<String>? validator;

  const UnderlinedField({
    super.key,
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  const UnderlinedField.number({
    super.key,
    required this.controller,
    required this.hint,
    this.validator,
  }) : keyboardType = TextInputType.number;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.lightTextMuted),
        enabledBorder: _border(AppColors.lightDivider),
        focusedBorder: _border(AppColors.goldDim),
        errorBorder: _border(AppColors.maroon),
        focusedErrorBorder: _border(AppColors.maroon),
      ),
    );
  }

  InputBorder _border(Color color) =>
      UnderlineInputBorder(borderSide: BorderSide(color: color));
}

class PickerField extends StatelessWidget {
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const PickerField({
    super.key,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.lightDivider)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(value, style: Theme.of(context).textTheme.bodyLarge),
            ),
            Icon(icon, size: 16, color: AppColors.goldDim),
          ],
        ),
      ),
    );
  }
}

class MalaSizeField extends StatelessWidget {
  static const defaultSize = 108;
  static const _commonSizes = [defaultSize, 111, 116];

  final TextEditingController controller;

  const MalaSizeField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: UnderlinedField.number(
            controller: controller,
            hint: '$defaultSize',
          ),
        ),
        for (final size in _commonSizes)
          GestureDetector(
            onTap: () => controller.text = size.toString(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
              child: Text(
                '$size',
                style: GoogleFonts.poppins(
                  color: AppColors.goldDim,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
