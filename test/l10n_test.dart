import 'dart:convert';
import 'dart:io';

import 'package:drub/core/l10n/app_strings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> texts(String language) => {
        ...jsonDecode(
          File('lib/core/l10n/arb/app_$language.arb').readAsStringSync(),
        ) as Map<String, dynamic>,
      }..removeWhere((key, _) => key.startsWith('@'));

  test('every language has every text', () {
    final expected = texts('en').keys.toSet();
    for (final locale in S.supportedLocales) {
      final translated = texts(locale.languageCode);
      expect(translated.keys.toSet(), expected, reason: '$locale');
      expect(translated.values, everyElement(isNotEmpty), reason: '$locale');
    }
  });

  test('numbers follow the language', () {
    String format(String language) =>
        lookupS(Locale(language)).number(100000);

    expect(format('pt'), '100.000');
    expect(format('en'), '100,000');
    expect(format('es'), '100.000');
    expect(format('fr'), '100\u202f000');
  });
}
