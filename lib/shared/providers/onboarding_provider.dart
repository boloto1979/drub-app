import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'preferences_provider.dart';

part 'onboarding_provider.g.dart';

const _onboardingDoneKey = 'onboarding_done';

@Riverpod(keepAlive: true)
class OnboardingNotifier extends _$OnboardingNotifier {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider).valueOrNull;
    return prefs?.getBool(_onboardingDoneKey) ?? false;
  }

  Future<void> complete() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setBool(_onboardingDoneKey, true);
    state = true;
  }
}
