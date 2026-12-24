import 'dart:async';

import 'package:drub/features/backup/data/google/automatic_backup.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late StreamController<void> changes;
  late bool due;
  late int backups;

  setUp(() {
    changes = StreamController<void>();
    due = false;
    backups = 0;
  });

  AutomaticBackup start() => AutomaticBackup(
        changes: changes.stream,
        onChange: () async => due = true,
        isDue: () => due,
        backUp: () async => backups++,
      );

  test('backs up what was left from before when the app opens', () {
    fakeAsync((async) {
      due = true;
      start();
      async.elapse(Duration.zero);
      expect(backups, 1);
    });
  });

  test('waits for the malas to stop before backing up', () {
    fakeAsync((async) {
      start();
      async.elapse(Duration.zero);
      for (var i = 0; i < 5; i++) {
        changes.add(null);
        async.elapse(const Duration(seconds: 10));
      }
      expect(backups, 0);
      async.elapse(AutomaticBackup.quietTime);
      expect(backups, 1);
    });
  });

  test('tries again later', () {
    fakeAsync((async) {
      final backup = start();
      async.elapse(Duration.zero);
      due = true;
      backup.retryLater();
      async.elapse(AutomaticBackup.retryTime);
      expect(backups, 1);
    });
  });

  test('stops when closed', () {
    fakeAsync((async) {
      final backup = start();
      due = true;
      backup.dispose();
      async.elapse(const Duration(hours: 1));
      expect(backups, 0);
    });
  });
}
