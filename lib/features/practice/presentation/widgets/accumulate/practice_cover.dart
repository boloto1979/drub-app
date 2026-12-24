import 'dart:io';

import 'package:flutter/material.dart';

class PracticeCover extends StatelessWidget {
  static const _placeholder = 'assets/images/gura-placeholder.png';
  static const _faceHeight = Alignment(0, -0.64);

  final String? imagePath;

  const PracticeCover({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    return Image(
      image: path == null
          ? const AssetImage(_placeholder)
          : FileImage(File(path)) as ImageProvider,
      fit: BoxFit.cover,
      alignment: _faceHeight,
      excludeFromSemantics: true,
    );
  }
}
