import 'package:vibration/vibration.dart';

class CountVibration {
  const CountVibration();

  Future<void> mala() => _vibrate(const Duration(milliseconds: 40));

  Future<void> dailyGoalMet() => _vibrate(const Duration(milliseconds: 400));

  Future<void> _vibrate(Duration duration) async {
    try {
      await Vibration.vibrate(duration: duration.inMilliseconds);
    } on Exception {
      return;
    }
  }
}
