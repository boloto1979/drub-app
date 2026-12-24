import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class KeepScreenOn extends StatefulWidget {
  final Widget child;

  const KeepScreenOn({super.key, required this.child});

  @override
  State<KeepScreenOn> createState() => _KeepScreenOnState();
}

class _KeepScreenOnState extends State<KeepScreenOn> {
  @override
  void initState() {
    super.initState();
    unawaited(_toggle(enable: true));
  }

  @override
  void dispose() {
    unawaited(_toggle(enable: false));
    super.dispose();
  }

  Future<void> _toggle({required bool enable}) async {
    try {
      await WakelockPlus.toggle(enable: enable);
    } on Exception {
      return;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
