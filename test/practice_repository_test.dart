import 'package:drub/features/practice/data/models/practice_entry.dart';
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
