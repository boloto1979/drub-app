import 'package:flutter/foundation.dart';

abstract final class GoogleBackupConfig {
  static const serverClientId = '';
  static const iosClientId = '';

  static bool get isAvailable => switch (defaultTargetPlatform) {
        TargetPlatform.android => serverClientId.isNotEmpty,
        TargetPlatform.iOS => iosClientId.isNotEmpty,
        _ => false,
      };
}
