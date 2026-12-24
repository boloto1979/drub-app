import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../data/practice_image_store.dart';

class PracticeImageField extends StatelessWidget {
  final String? imagePath;
  final double height;
  final ValueChanged<String> onPicked;

  const PracticeImageField({
    super.key,
    required this.imagePath,
    required this.height,
    required this.onPicked,
  });

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    return GestureDetector(
      onTap: _pick,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.lightDivider),
          borderRadius: BorderRadius.circular(4),
        ),
        child: path == null
            ? const _EmptyImage()
            : ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.file(
                  File(path),
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
      ),
    );
  }

  Future<void> _pick() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: false,
    );
    if (picked == null) return;
    final store = await PracticeImageStore.open();
    onPicked(await store.copyFrom(picked.path));
  }
}

class _EmptyImage extends StatelessWidget {
  const _EmptyImage();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.add_photo_alternate_outlined,
          color: AppColors.lightTextMuted,
          size: 32,
        ),
        const SizedBox(height: 8),
        Text(
          S.of(context).addImage,
          style: GoogleFonts.poppins(
            color: AppColors.lightTextMuted,
            fontSize: 10,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}
