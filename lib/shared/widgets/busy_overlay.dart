import 'package:flutter/material.dart';

class BusyOverlay extends StatelessWidget {
  final bool busy;
  final Widget child;

  const BusyOverlay({super.key, required this.busy, required this.child});

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          child,
          if (busy)
            const ColoredBox(
              color: Color(0x33000000),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      );
}
