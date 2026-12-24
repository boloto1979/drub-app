import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/l10n/app_strings.dart';
import 'preferences_provider.dart';

part 'locale_provider.g.dart';

const _localeKey = 'locale';

@Riverpod(keepAlive: true)
class LocaleNotifier extends _$LocaleNotifier {
  @override
  Locale? build() {
    final prefs = ref.watch(sharedPreferencesProvider).valueOrNull;
    final saved = prefs?.getString(_localeKey);
    return S.supportedLocales
        .where((locale) => locale.languageCode == saved)
        .firstOrNull;
  }

  Future<void> choose(Locale locale) async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString(_localeKey, locale.languageCode);
    state = locale;
  }

  Future<void> followPhone() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.remove(_localeKey);
    state = null;
  }
}
