import 'dart:async';

class AutomaticBackup {
  AutomaticBackup({
    required Stream<void> changes,
    required Future<void> Function() onChange,
    required bool Function() isDue,
    required Future<void> Function() backUp,
  })  : _isDue = isDue,
        _backUp = backUp {
    _changes = changes.listen((_) async {
      await onChange();
      _schedule(quietTime);
    });
    check();
  }

  static const quietTime = Duration(seconds: 30);
  static const retryTime = Duration(minutes: 1);

  final bool Function() _isDue;
  final Future<void> Function() _backUp;
  late final StreamSubscription<void> _changes;
  Timer? _timer;
  bool _disposed = false;

  void check() => _schedule(Duration.zero);

  void retryLater() => _schedule(retryTime);

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _changes.cancel();
  }

  void _schedule(Duration delay) {
    if (_disposed) return;
    _timer?.cancel();
    _timer = Timer(delay, () {
      if (_isDue()) _backUp();
    });
  }
}
