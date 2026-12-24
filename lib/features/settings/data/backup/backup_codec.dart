import '../../../practice/data/models/practice_entry.dart';
import '../../../practice/data/models/practice_goal.dart';
import '../../../practice/data/models/practice_group.dart';

typedef Json = Map<String, dynamic>;

class UnsupportedBackupVersion implements Exception {
  const UnsupportedBackupVersion(this.version);

  final Object? version;
}

abstract final class BackupCodec {
  static const version = 2;

  static Json upgrade(Json data) => switch (data['version']) {
        version => data,
        1 => _upgradeFromV1(data),
        final other => throw UnsupportedBackupVersion(other),
      };

  static List<Json> list(Json data, String key) =>
      (data[key] as List).cast<Json>();

  static Json _upgradeFromV1(Json data) {
    final goals = list(data, 'goals');
    final idsByName = {
      for (final (id, goal) in goals.indexed) goal['practiceName']: id,
    };
    return {
      ...data,
      'version': version,
      'groups': <Json>[],
      'goals': [
        for (final (id, goal) in goals.indexed) {...goal, 'id': id},
      ],
      'entries': [
        for (final entry in list(data, 'entries'))
          {...entry, 'goalId': idsByName[entry['practiceName']]},
      ],
    };
  }

  static Json groupToJson(PracticeGroup group) => {
        'id': group.id,
        'name': group.name,
        'sortOrder': group.sortOrder,
      };

  static Json goalToJson(PracticeGoal goal, {required Json? image}) => {
        'id': goal.id,
        'practiceName': goal.practiceName,
        'targetCount': goal.targetCount,
        'currentCount': goal.currentCount,
        'malaSize': goal.malaSize,
        'dailyGoal': goal.dailyGoal,
        'groupId': goal.groupId,
        'image': image,
        'startedAt': goal.startedAt.toIso8601String(),
        'lastAccumulatedAt': goal.lastAccumulatedAt?.toIso8601String(),
        'completedAt': goal.completedAt?.toIso8601String(),
      };

  static PracticeGoal goalFromJson(Json json) => PracticeGoal()
    ..practiceName = json['practiceName'] as String
    ..targetCount = json['targetCount'] as int
    ..currentCount = json['currentCount'] as int
    ..malaSize = (json['malaSize'] as int?) ?? 108
    ..dailyGoal = json['dailyGoal'] as int?
    ..startedAt = DateTime.parse(json['startedAt'] as String)
    ..lastAccumulatedAt = _date(json['lastAccumulatedAt'])
    ..completedAt = _date(json['completedAt']);

  static Json entryToJson(PracticeEntry entry) => {
        'goalId': entry.goalId,
        'practiceName': entry.practiceName,
        'count': entry.count,
        'date': entry.date.toIso8601String(),
        'notes': entry.notes,
      };

  static PracticeEntry entryFromJson(Json json) => PracticeEntry()
    ..practiceName = json['practiceName'] as String
    ..count = json['count'] as int
    ..date = DateTime.parse(json['date'] as String)
    ..notes = json['notes'] as String?;

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.parse(value as String);
}
