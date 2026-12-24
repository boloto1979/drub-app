import 'dart:convert';
import 'dart:io';

import 'package:drub/core/l10n/app_strings.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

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

  test('dates follow the language', () async {
    await initializeDateFormatting();
    String format(String language) =>
        lookupS(Locale(language)).date(DateTime(2026, 5, 4));

    expect(format('pt'), '4 de mai. de 2026');
    expect(format('en'), 'May 4, 2026');
    expect(format('es'), '4 may 2026');
    expect(format('fr'), '4 mai 2026');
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
