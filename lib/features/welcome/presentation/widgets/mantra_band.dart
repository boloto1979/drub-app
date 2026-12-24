import 'package:flutter/material.dart';

class MantraBand extends StatelessWidget {
  const MantraBand({super.key});

  static const _imageSize = Size(875, 182);
  static const _hiddenStart = 300.0;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox(
          height: 220,
          child: ClipRect(
            child: Stack(
              children: [
                Positioned(
                  left: -_hiddenStart,
                  top: 24,
                  width: _imageSize.width,
                  height: _imageSize.height,
                  child: Image.asset(
                    'assets/images/vajra-guru.png',
                    opacity: const AlwaysStoppedAnimation(0.22),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
