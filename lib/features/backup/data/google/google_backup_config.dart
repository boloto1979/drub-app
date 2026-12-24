import 'package:flutter/foundation.dart';

abstract final class GoogleBackupConfig {
  static const serverClientId =
      '367772108353-odk9lriuure91tmgdnhfant54jilefhf.apps.googleusercontent.com';
  static const iosClientId = '';

  static bool get isAvailable => switch (defaultTargetPlatform) {
        TargetPlatform.android => serverClientId.isNotEmpty,
        TargetPlatform.iOS => iosClientId.isNotEmpty,
        _ => false,
      };
}
