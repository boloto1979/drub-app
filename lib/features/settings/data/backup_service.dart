import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:isar/isar.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../practice/data/models/practice_entry.dart';
import '../../practice/data/models/practice_goal.dart';
import '../../practice/data/models/practice_group.dart';

enum ImportResult { success, cancelled, error, versionMismatch }

class BackupService {
  BackupService(this._isar);

  static const _version = 2;

  final Isar _isar;

  Future<void> exportBackup() async {
    final json =
        const JsonEncoder.withIndent('  ').convert(await buildBackup());
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/drub_backup.json');
    await file.writeAsString(json);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json')],
      subject: 'Drub Backup',
    );
  }

  Future<Map<String, dynamic>> buildBackup() async {
    final goals = await _isar.practiceGoals.where().findAll();
    final groups = await _isar.practiceGroups.where().findAll();
    final entries = await _isar.practiceEntrys.where().findAll();

    return {
      'version': _version,
      'exportedAt': DateTime.now().toIso8601String(),
      'groups': groups.map(_groupToJson).toList(),
      'goals': [for (final goal in goals) await _goalToJson(goal)],
      'entries': entries.map(_entryToJson).toList(),
    };
  }

  Future<ImportResult> importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result == null || result.files.isEmpty) return ImportResult.cancelled;

    final path = result.files.first.path;
    if (path == null) return ImportResult.error;

    final String raw;
    try {
      raw = await File(path).readAsString();
    } catch (_) {
      return ImportResult.error;
    }

    final Map<String, dynamic> data;
    try {
      data = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return ImportResult.error;
    }

    if (data['version'] != 1 && data['version'] != _version) {
      return ImportResult.versionMismatch;
    }

    try {
      final docs = await getApplicationDocumentsDirectory();
      await restoreBackup(data, Directory(p.join(docs.path, 'practice_images')));
    } catch (_) {
      return ImportResult.error;
    }

    return ImportResult.success;
  }

  /// Adds the practices in [data] whose names are not in the app yet, with
  /// their groups, entries and images. Nothing is kept if any step fails.
  Future<void> restoreBackup(
    Map<String, dynamic> data,
    Directory imagesDir,
  ) async {
    final isLegacy = data['version'] == 1;
    final existingNames = (await _isar.practiceGoals.where().findAll())
        .map((g) => g.practiceName)
        .toSet();
    final goalsJson = (data['goals'] as List)
        .cast<Map<String, dynamic>>()
        .where((g) => !existingNames.contains(g['practiceName']))
        .toList();
    final entriesJson = (data['entries'] as List).cast<Map<String, dynamic>>();
    final groupsJson =
        (data['groups'] as List? ?? const []).cast<Map<String, dynamic>>();
    if (goalsJson.isEmpty) return;

    final goals = goalsJson.map(_goalFromJson).toList();
    final writtenImages = <File>[];

    try {
      for (var i = 0; i < goals.length; i++) {
        if (isLegacy) {
          // Version 1 only has the path, valid just on the original device.
          final path = goalsJson[i]['imagePath'] as String?;
          if (path != null && await File(path).exists()) {
            goals[i].imagePath = path;
          }
          continue;
        }
        final image = goalsJson[i]['image'] as Map<String, dynamic>?;
        if (image == null) continue;
        await imagesDir.create(recursive: true);
        final stamp = DateTime.now().microsecondsSinceEpoch;
        final extension = p.extension(p.basename(image['name'] as String));
        final file = File(p.join(imagesDir.path, 'import_${stamp}_$i$extension'));
        writtenImages.add(file);
        await file.writeAsBytes(base64Decode(image['data'] as String));
        goals[i].imagePath = file.path;
      }

      await _isar.writeTxn(() async {
        final groupIds = await _restoreGroups(
          groupsJson,
          goalsJson.map((g) => g['groupId']).toSet(),
        );
        for (var i = 0; i < goals.length; i++) {
          goals[i].groupId = groupIds[goalsJson[i]['groupId']];
        }
        await _isar.practiceGoals.putAll(goals);

        // Version 1 entries only know the practice name.
        final goalIds = {
          for (var i = 0; i < goals.length; i++)
            goalsJson[i][isLegacy ? 'practiceName' : 'id']: goals[i].id,
        };
        final entries = <PracticeEntry>[];
        for (final json in entriesJson) {
          final goalId = goalIds[json[isLegacy ? 'practiceName' : 'goalId']];
          if (goalId != null) entries.add(_entryFromJson(json)..goalId = goalId);
        }
        await _isar.practiceEntrys.putAll(entries);
      });
    } catch (_) {
      for (final file in writtenImages) {
        if (await file.exists()) await file.delete();
      }
      rethrow;
    }
  }

  /// Creates the groups in [usedIds] that are missing, reusing the ones with the
  /// same name. Returns the current id for each id in the backup.
  Future<Map<int, int>> _restoreGroups(
    List<Map<String, dynamic>> groupsJson,
    Set<Object?> usedIds,
  ) async {
    final existing = await _isar.practiceGroups.where().findAll();
    final idsByName = {for (final g in existing) g.name: g.id};
    var nextOrder = existing.fold(0, (n, g) => max(n, g.sortOrder + 1));

    final sorted = groupsJson.where((g) => usedIds.contains(g['id'])).toList()
      ..sort((a, b) => (a['sortOrder'] as int).compareTo(b['sortOrder'] as int));
    final result = <int, int>{};
    for (final json in sorted) {
      final name = json['name'] as String;
      var id = idsByName[name];
      if (id == null) {
        id = await _isar.practiceGroups.put(
          PracticeGroup()
            ..name = name
            ..sortOrder = nextOrder++,
        );
        idsByName[name] = id;
      }
      result[json['id'] as int] = id;
    }
    return result;
  }

  Map<String, dynamic> _groupToJson(PracticeGroup g) => {
        'id': g.id,
        'name': g.name,
        'sortOrder': g.sortOrder,
      };

  Future<Map<String, dynamic>?> _imageToJson(String? path) async {
    if (path == null) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    return {
      'name': p.basename(path),
      'data': base64Encode(await file.readAsBytes()),
    };
  }

  Future<Map<String, dynamic>> _goalToJson(PracticeGoal g) async => {
        'id': g.id,
        'practiceName': g.practiceName,
        'targetCount': g.targetCount,
        'currentCount': g.currentCount,
        'malaSize': g.malaSize,
        'dailyGoal': g.dailyGoal,
        'groupId': g.groupId,
        'image': await _imageToJson(g.imagePath),
        'startedAt': g.startedAt.toIso8601String(),
        'lastAccumulatedAt': g.lastAccumulatedAt?.toIso8601String(),
        'completedAt': g.completedAt?.toIso8601String(),
      };

  PracticeGoal _goalFromJson(Map<String, dynamic> j) => PracticeGoal()
    ..practiceName = j['practiceName'] as String
    ..targetCount = j['targetCount'] as int
    ..currentCount = j['currentCount'] as int
    ..malaSize = (j['malaSize'] as int?) ?? 108
    ..dailyGoal = j['dailyGoal'] as int?
    ..startedAt = DateTime.parse(j['startedAt'] as String)
    ..lastAccumulatedAt = j['lastAccumulatedAt'] != null
        ? DateTime.parse(j['lastAccumulatedAt'] as String)
        : null
    ..completedAt = j['completedAt'] != null
        ? DateTime.parse(j['completedAt'] as String)
        : null;

  Map<String, dynamic> _entryToJson(PracticeEntry e) => {
        'goalId': e.goalId,
        'practiceName': e.practiceName,
        'count': e.count,
        'date': e.date.toIso8601String(),
        'notes': e.notes,
      };

  PracticeEntry _entryFromJson(Map<String, dynamic> j) => PracticeEntry()
    ..practiceName = j['practiceName'] as String
    ..count = j['count'] as int
    ..date = DateTime.parse(j['date'] as String)
    ..notes = j['notes'] as String?;
}
