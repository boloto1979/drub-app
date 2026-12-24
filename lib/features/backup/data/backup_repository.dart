import 'dart:math';

import 'package:async/async.dart';
import 'package:isar/isar.dart';

import '../../practice/data/models/practice_entry.dart';
import '../../practice/data/models/practice_goal.dart';
import '../../practice/data/models/practice_group.dart';
import '../../practice/data/practice_image_store.dart';
import 'backup_codec.dart';
import 'backup_images.dart';

class BackupRepository {
  BackupRepository(this._isar);

  final Isar _isar;

  Stream<void> watchChanges() => StreamGroup.merge([
        _isar.practiceGoals.watchLazy(),
        _isar.practiceEntrys.watchLazy(),
        _isar.practiceGroups.watchLazy(),
      ]);

  Future<Set<String>> practiceNames() async {
    final goals = await _isar.practiceGoals.where().findAll();
    return goals.map((goal) => goal.practiceName).toSet();
  }

  Future<Json> build({bool includeImages = true}) async {
    final groups = await _isar.practiceGroups.where().findAll();
    final goals = await _isar.practiceGoals.where().findAll();
    final entries = await _isar.practiceEntrys.where().findAll();

    return {
      'version': BackupCodec.version,
      'exportedAt': DateTime.now().toIso8601String(),
      'groups': groups.map(BackupCodec.groupToJson).toList(),
      'goals': [
        for (final goal in goals)
          BackupCodec.goalToJson(
            goal,
            image: includeImages
                ? await BackupImages.encode(goal.imagePath)
                : null,
          ),
      ],
      'entries': entries.map(BackupCodec.entryToJson).toList(),
    };
  }

  Future<void> restore(Json backup, PracticeImageStore imageStore) async {
    final data = BackupCodec.upgrade(backup);
    final newGoals = await _goalsNotInApp(BackupCodec.list(data, 'goals'));
    if (newGoals.isEmpty) return;

    final images = BackupImages(imageStore);
    try {
      final goalsByBackupId = <int, PracticeGoal>{};
      for (final json in newGoals) {
        goalsByBackupId[json['id'] as int] = BackupCodec.goalFromJson(json)
          ..imagePath = await images.restore(json);
      }

      await _isar.writeTxn(() async {
        final groupIds = await _restoreGroups(
          BackupCodec.list(data, 'groups'),
          usedBy: newGoals,
        );
        for (final json in newGoals) {
          goalsByBackupId[json['id']]!.groupId = groupIds[json['groupId']];
        }
        await _isar.practiceGoals.putAll(goalsByBackupId.values.toList());
        await _restoreEntries(
          BackupCodec.list(data, 'entries'),
          goalsByBackupId,
        );
      });
    } catch (_) {
      await images.undo();
      rethrow;
    }
  }

  Future<List<Json>> _goalsNotInApp(List<Json> goals) async {
    final names = await practiceNames();
    return goals
        .where((json) => !names.contains(json['practiceName']))
        .toList();
  }

  Future<Map<int, int>> _restoreGroups(
    List<Json> groups, {
    required List<Json> usedBy,
  }) async {
    final usedIds = usedBy.map((goal) => goal['groupId']).toSet();
    final existing = await _isar.practiceGroups.where().findAll();
    final idsByName = {for (final group in existing) group.name: group.id};
    var nextOrder =
        existing.fold(0, (order, group) => max(order, group.sortOrder + 1));

    final used = groups.where((group) => usedIds.contains(group['id'])).toList()
      ..sort((a, b) => (a['sortOrder'] as int).compareTo(b['sortOrder'] as int));

    final idsByBackupId = <int, int>{};
    for (final json in used) {
      final name = json['name'] as String;
      idsByBackupId[json['id'] as int] = idsByName[name] ??=
          await _isar.practiceGroups.put(
        PracticeGroup()
          ..name = name
          ..sortOrder = nextOrder++,
      );
    }
    return idsByBackupId;
  }

  Future<void> _restoreEntries(
    List<Json> entries,
    Map<int, PracticeGoal> goalsByBackupId,
  ) =>
      _isar.practiceEntrys.putAll([
        for (final json in entries)
          if (goalsByBackupId[json['goalId']] case final goal?)
            BackupCodec.entryFromJson(json)..goalId = goal.id,
      ]);
}
