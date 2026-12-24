import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:drub/features/practice/data/models/practice_entry.dart';
import 'package:drub/features/practice/data/models/practice_goal.dart';
import 'package:drub/features/practice/data/models/practice_group.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';

/// Opens an empty database that is deleted when the test ends.
Future<Isar> openTestIsar() async {
  await Isar.initializeIsarCore(libraries: {Abi.current(): _libraryPath()});
  final dir = await Directory.systemTemp.createTemp('drub_test');
  final isar = await Isar.open(
    [PracticeEntrySchema, PracticeGoalSchema, PracticeGroupSchema],
    directory: dir.path,
    name: dir.path.split(Platform.pathSeparator).last,
  );
  addTearDown(() async {
    await isar.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });
  return isar;
}

/// Desktop library shipped with isar_flutter_libs, so tests need no download.
String _libraryPath() {
  final config = jsonDecode(
    File('.dart_tool/package_config.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final package = (config['packages'] as List)
      .cast<Map<String, dynamic>>()
      .firstWhere((p) => p['name'] == 'isar_flutter_libs');
  final root = Uri.parse(package['rootUri'] as String).toFilePath();
  if (Platform.isMacOS) return '$root/macos/libisar.dylib';
  if (Platform.isWindows) return '$root/windows/isar.dll';
  return '$root/linux/libisar.so';
}

PracticeGoal testGoal(String name, {int current = 0, int target = 100000}) =>
    PracticeGoal()
      ..practiceName = name
      ..targetCount = target
      ..currentCount = current
      ..startedAt = DateTime(2026, 1, 10);
