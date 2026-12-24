import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../shared/providers/preferences_provider.dart';
import '../data/count_vibration.dart';

part 'count_vibration_provider.g.dart';

const _vibrateOnCountKey = 'vibrate_on_count';

@riverpod
CountVibration countVibration(Ref ref) => const CountVibration();

@Riverpod(keepAlive: true)
class VibrateOnCount extends _$VibrateOnCount {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider).valueOrNull;
    return prefs?.getBool(_vibrateOnCountKey) ?? false;
  }

  Future<void> change(bool enabled) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setBool(_vibrateOnCountKey, enabled);
    state = enabled;
    if (enabled) await ref.read(countVibrationProvider).mala();
  }
}
