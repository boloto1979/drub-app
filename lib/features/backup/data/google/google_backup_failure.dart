import 'dart:async';
import 'dart:io';

import 'package:googleapis/drive/v3.dart' show DetailedApiRequestError;
import 'package:http/http.dart' as http;

import '../backup_codec.dart';

enum GoogleBackupFailure {
  offline,
  signInRequired,
  driveFull,
  unsupportedVersion,
  unknown;

  factory GoogleBackupFailure.from(Object error) => switch (error) {
        GoogleBackupException(:final failure) => failure,
        IOException() ||
        http.ClientException() ||
        TimeoutException() =>
          offline,
        UnsupportedBackupVersion() => unsupportedVersion,
        DetailedApiRequestError(status: 401) => signInRequired,
        DetailedApiRequestError(status: 403, :final errors) =>
          _fromReasons(errors.map((detail) => detail.reason)),
        _ => unknown,
      };

  static GoogleBackupFailure _fromReasons(Iterable<String?> reasons) {
    if (reasons.contains('storageQuotaExceeded')) return driveFull;
    if (reasons.contains('insufficientPermissions')) return signInRequired;
    return unknown;
  }
}

class GoogleBackupException implements Exception {
  const GoogleBackupException(this.failure);

  final GoogleBackupFailure failure;
}
