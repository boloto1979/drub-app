import 'package:flutter/material.dart' show DateUtils;
import 'package:isar/isar.dart';

import '../models/accumulation_record.dart';
import '../models/practice_goal.dart';
import '../models/practice_entry.dart';

class PracticeRepository {
  PracticeRepository(this._isar);

  final Isar _isar;

  Stream<List<PracticeGoal>> watchAll() =>
      _isar.practiceGoals.where().watch(fireImmediately: true);

  Stream<PracticeGoal?> watchGoal(int id) =>
      _isar.practiceGoals.watchObject(id, fireImmediately: true);

  Future<List<PracticeGoal>> getAll() =>
      _isar.practiceGoals.where().findAll();

  Future<void> addGoal(PracticeGoal goal) =>
      _isar.writeTxn(() => _isar.practiceGoals.put(goal));

  Future<void> updateGoal(PracticeGoal goal) => _isar.writeTxn(() async {
        final stored = await _isar.practiceGoals.get(goal.id);
        final diff =
            goal.currentCount - (stored?.currentCount ?? goal.currentCount);
        if (diff > 0) goal.lastAccumulatedAt = DateTime.now();
        await _isar.practiceGoals.put(goal);
        if (diff != 0) await _record(goal, diff);
      });

  Future<void> deleteGoal(int id) => _isar.writeTxn(() async {
        await _isar.practiceEntrys.filter().goalIdEqualTo(id).deleteAll();
        await _isar.practiceGoals.delete(id);
      });

  Future<void> linkLegacyEntries() async {
    final unlinked =
        await _isar.practiceEntrys.filter().goalIdIsNull().findAll();
    if (unlinked.isEmpty) return;

    final goals = await getAll();
    final linked = <PracticeEntry>[];
    for (final entry in unlinked) {
      final owners = goals.where((g) =>
          g.practiceName == entry.practiceName &&
          !entry.date.isBefore(g.startedAt));
      if (owners.length == 1) linked.add(entry..goalId = owners.first.id);
    }
    if (linked.isEmpty) return;
    await _isar.writeTxn(() => _isar.practiceEntrys.putAll(linked));
  }

  Future<int> getTodayCount(int goalId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    final entries = await _isar.practiceEntrys
        .filter()
        .goalIdEqualTo(goalId)
        .dateBetween(startOfDay, endOfDay)
        .findAll();
    return entries.fold<int>(0, (sum, e) => sum + e.count);
  }

  Stream<int?> watchLastDayCount(int goalId) => _isar.practiceEntrys
      .filter()
      .goalIdEqualTo(goalId)
      .sortByDateDesc()
      .watch(fireImmediately: true)
      .map(_lastDayCount);

  static int? _lastDayCount(List<PracticeEntry> newestFirst) {
    final countsByDay = <DateTime, int>{};
    for (final entry in newestFirst) {
      final day = DateUtils.dateOnly(entry.date);
      countsByDay[day] = (countsByDay[day] ?? 0) + entry.count;
    }

    var pendingCorrection = 0;
    for (final dayCount in countsByDay.values) {
      final count = dayCount + pendingCorrection;
      if (count > 0) return count;
      pendingCorrection = count;
    }
    return null;
  }

  Future<AccumulationRecord> addAccumulation(PracticeGoal goal, int count) =>
      _isar.writeTxn(() async {
        final accumulatedBefore = goal.lastAccumulatedAt;
        final completedBefore = goal.completedAt;

        goal.currentCount += count;
        goal.lastAccumulatedAt = DateTime.now();
        if (goal.currentCount >= goal.targetCount) {
          goal.completedAt ??= DateTime.now();
        }

        await _isar.practiceGoals.put(goal);
        return AccumulationRecord(
          entryId: await _record(goal, count),
          count: count,
          accumulatedBefore: accumulatedBefore,
          completedBefore: completedBefore,
        );
      });

  Future<void> undoAccumulation(PracticeGoal goal, AccumulationRecord record) =>
      _isar.writeTxn(() async {
        goal
          ..currentCount -= record.count
          ..lastAccumulatedAt = record.accumulatedBefore
          ..completedAt = record.completedBefore;
        await _isar.practiceGoals.put(goal);
        await _isar.practiceEntrys.delete(record.entryId);
      });

  Future<void> setAccumulation(PracticeGoal goal, int newTotal) async {
    await _isar.writeTxn(() async {
      final diff = newTotal - goal.currentCount;
      goal.currentCount = newTotal;
      goal.lastAccumulatedAt = DateTime.now();

      if (newTotal >= goal.targetCount) {
        goal.completedAt ??= DateTime.now();
      } else {
        goal.completedAt = null;
      }

      await _isar.practiceGoals.put(goal);

      if (diff != 0) await _record(goal, diff);
    });
  }

  Future<int> _record(PracticeGoal goal, int count) =>
      _isar.practiceEntrys.put(
        PracticeEntry()
          ..goalId = goal.id
          ..practiceName = goal.practiceName
          ..count = count
          ..date = DateTime.now(),
      );
}
