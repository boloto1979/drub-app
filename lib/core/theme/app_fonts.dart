import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppFonts {
  static const _bundledFamilies = ['CormorantGaramond', 'Poppins'];

  static void useBundledOnly() {
    GoogleFonts.config.allowRuntimeFetching = false;
    LicenseRegistry.addLicense(_licenses);
  }

  static Stream<LicenseEntry> _licenses() async* {
    for (final family in _bundledFamilies) {
      final text = await rootBundle.loadString('assets/fonts/OFL-$family.txt');
      yield LicenseEntryWithLineBreaks([family], text);
    }
  }
}
