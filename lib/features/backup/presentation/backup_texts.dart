import 'package:flutter/material.dart' show DateUtils;
import 'package:intl/intl.dart';

import '../../../core/l10n/app_strings.dart';
import '../data/google/google_backup_failure.dart';

extension BackupTexts on S {
  String moment(DateTime when, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final time = DateFormat.jm(localeName).format(when);
    if (DateUtils.isSameDay(when, today)) return todayAt(time);
    if (DateUtils.isSameDay(when, DateUtils.addDaysToDate(today, -1))) {
      return yesterdayAt(time);
    }
    return when.year == today.year
        ? DateFormat.MMMMd(localeName).format(when)
        : DateFormat.yMMMMd(localeName).format(when);
  }

  String backupFailure(GoogleBackupFailure failure) => switch (failure) {
        GoogleBackupFailure.offline => backupOffline,
        GoogleBackupFailure.signInRequired => backupSignInAgain,
        GoogleBackupFailure.driveFull => backupDriveFull,
        GoogleBackupFailure.unsupportedVersion => importVersionError,
        GoogleBackupFailure.unknown => backupFailed,
      };
}
