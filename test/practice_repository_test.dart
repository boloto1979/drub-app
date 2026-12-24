import 'package:drub/features/practice/data/models/practice_entry.dart';
import 'package:drub/features/practice/data/models/practice_goal.dart';
import 'package:drub/features/practice/data/repositories/practice_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar/isar.dart';

import 'support/test_isar.dart';

void main() {
  late Isar isar;
  late PracticeRepository repo;

  setUp(() async {
    isar = await openTestIsar();
    repo = PracticeRepository(isar);
  });

  Future<List<PracticeEntry>> entries() =>
      isar.practiceEntrys.where().findAll();

  Future<void> addLegacyEntry(String name, DateTime date) =>
      isar.writeTxn(() => isar.practiceEntrys.put(PracticeEntry()
        ..practiceName = name
        ..count = 108
        ..date = date));

  test('renaming keeps the history', () async {
    final goal = testGoal('Tara');
    await repo.addGoal(goal);
    await repo.addAccumulation(goal, 108);

    await repo.addGoal(goal..practiceName = 'Tara Verde');
    await repo.setAccumulation(goal, 100);

    expect(await repo.getTodayCount(goal.id), 100);
  });

  test('deleting removes only the history of that practice', () async {
    final tara = testGoal('Tara');
    final other = testGoal('Tara');
    await repo.addGoal(tara);
    await repo.addGoal(other);
    await repo.addAccumulation(tara, 108);
    await repo.addAccumulation(other, 111);

    await repo.deleteGoal(tara.id);

    expect((await entries()).map((e) => e.count), [111]);
    expect((await repo.getAll()).map((g) => g.id), [other.id]);
  });

  test('editing without changing the total adds no history', () async {
    final goal = testGoal('Tara', current: 500);
    await repo.addGoal(goal);
    await repo.updateGoal(goal..practiceName = 'Tara Verde');

    expect(await entries(), isEmpty);
    expect((await repo.getAll()).single.practiceName, 'Tara Verde');
    expect((await repo.getAll()).single.lastAccumulatedAt, isNull);
  });

  test('raising the total in the edit form counts as practice', () async {
    final goal = testGoal('Tara', current: 500);
    await repo.addGoal(goal);
    await repo.updateGoal(goal..currentCount = 600);

    expect((await entries()).single.count, 100);
    expect((await repo.getAll()).single.lastAccumulatedAt, isNotNull);
  });

  group('watchLastDayCount', () {
    late PracticeGoal goal;

    setUp(() async {
      goal = testGoal('Tara');
      await repo.addGoal(goal);
    });

    Future<void> addEntry(int count, DateTime date) =>
        isar.writeTxn(() => isar.practiceEntrys.put(PracticeEntry()
          ..goalId = goal.id
          ..practiceName = goal.practiceName
          ..count = count
          ..date = date));

    Future<int?> lastDayCount() => repo.watchLastDayCount(goal.id).first;

    test('is empty without history', () async {
      expect(await lastDayCount(), isNull);
    });

    test('adds up everything done on the last day', () async {
      await addEntry(1000, DateTime(2026, 2, 1, 8));
      await addEntry(108, DateTime(2026, 2, 3, 7));
      await addEntry(108, DateTime(2026, 2, 3, 21));
      await addEntry(-16, DateTime(2026, 2, 3, 22));
      expect(await lastDayCount(), 200);
    });

    test('applies a later correction to the day before it', () async {
      await addEntry(108, DateTime(2026, 2, 1));
      await addEntry(-8, DateTime(2026, 2, 2));
      expect(await lastDayCount(), 100);
    });

    test('skips a day fully undone by corrections', () async {
      await addEntry(500, DateTime(2026, 2, 1));
      await addEntry(108, DateTime(2026, 2, 2));
      await addEntry(-208, DateTime(2026, 2, 3));
      expect(await lastDayCount(), 400);
    });

    test('follows a total changed in the edit form', () async {
      await repo.addAccumulation(goal, 1056);
      await repo.updateGoal(goal..currentCount = 300);
      expect(await lastDayCount(), 300);
      expect((await entries()).map((e) => e.count), [1056, -756]);
    });

    test('updates after a new accumulation', () async {
      final counts = repo.watchLastDayCount(goal.id);
      final expectation = expectLater(counts, emitsInOrder([null, 108]));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await repo.addAccumulation(goal, 108);
      await expectation;
    });
  });

  group('linkLegacyEntries', () {
    test('links by name', () async {
      final goal = testGoal('Tara');
      await repo.addGoal(goal);
      await addLegacyEntry('Tara', DateTime(2026, 2));

      await repo.linkLegacyEntries();

      expect((await entries()).single.goalId, goal.id);
    });

    test('ignores entries of a deleted practice with the same name', () async {
      await repo.addGoal(testGoal('Tara'));
      await addLegacyEntry('Tara', DateTime(2025, 12));

      await repo.linkLegacyEntries();

      expect((await entries()).single.goalId, isNull);
    });

    test('does not guess between practices with the same name', () async {
      await repo.addGoal(testGoal('Tara'));
      await repo.addGoal(testGoal('Tara'));
      await addLegacyEntry('Tara', DateTime(2026, 2));

      await repo.linkLegacyEntries();

      expect((await entries()).single.goalId, isNull);
    });
  });
}
