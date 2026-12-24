import 'package:intl/intl.dart';

import 'generated/app_localizations.dart';

export 'generated/app_localizations.dart';

extension LocalizedFormats on S {
  String number(int value) =>
      NumberFormat.decimalPattern(localeName).format(value);

  String date(DateTime value) => DateFormat.yMMMd(localeName).format(value);
}
