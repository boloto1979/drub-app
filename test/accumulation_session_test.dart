import 'package:drub/features/practice/data/models/practice_entry.dart';
import 'package:drub/features/practice/data/models/practice_goal.dart';
import 'package:drub/features/practice/data/repositories/practice_repository.dart';
import 'package:drub/features/practice/presentation/accumulation_session.dart';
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

  Future<AccumulationSession> start(PracticeGoal goal) async {
    await repo.addGoal(goal);
    final session = AccumulationSession(repo, goal);
    addTearDown(session.dispose);
    await session.load();
    return session;
  }

  test('fast taps all count', () async {
    final goal = testGoal('Tara');
    final session = await start(goal);

    await Future.wait([for (var i = 0; i < 20; i++) session.addMala()]);

    expect(session.count, 2160);
    expect(session.today, 2160);
    expect((await isar.practiceGoals.get(goal.id))!.currentCount, 2160);
    expect(await isar.practiceEntrys.count(), 20);
  });

  test('undo takes back only the last mala', () async {
    final goal = testGoal('Tara', current: 500);
    final session = await start(goal);
    expect(session.canUndo, isFalse);

    await session.addMala();
    final firstTap = goal.lastAccumulatedAt;
    await session.addMala();
    await session.undo();
    await session.undo();

    final stored = (await isar.practiceGoals.get(goal.id))!;
    expect(session.count, 108);
    expect(session.today, 108);
    expect(session.canUndo, isFalse);
    expect(stored.currentCount, 608);
    expect(goal.lastAccumulatedAt, firstTap);
    expect(await isar.practiceEntrys.count(), 1);
  });

  test('undo of the only mala leaves no trace of today', () async {
    final goal = testGoal('Tara', current: 500);
    final session = await start(goal);

    await session.addMala();
    await session.undo();

    final stored = (await isar.practiceGoals.get(goal.id))!;
    expect(stored.currentCount, 500);
    expect(stored.lastAccumulatedAt, isNull);
    expect(await repo.watchLastDayCount(goal.id).first, isNull);
  });

  test('undo reopens a practice finished by mistake', () async {
    final goal = testGoal('Tara', current: 950, target: 1000);
    final session = await start(goal);

    await session.addMala();
    expect(goal.completedAt, isNotNull);
    await session.undo();
    expect((await isar.practiceGoals.get(goal.id))!.completedAt, isNull);
  });

  test('malas after the end keep the completion date', () async {
    final finished = DateTime(2026, 3, 1);
    final goal = testGoal('Tara', current: 1000, target: 1000)
      ..completedAt = finished;
    final session = await start(goal);

    await session.addMala();
    await session.replaceCount(300);

    expect((await isar.practiceGoals.get(goal.id))!.completedAt, finished);
  });

  test('the daily goal is met once', () async {
    final session = await start(testGoal('Tara')..dailyGoal = 216);

    expect(await session.addMala(), isFalse);
    expect(await session.addMala(), isTrue);
    expect(session.dailyGoalMet, isTrue);
    expect(await session.addMala(), isFalse);
  });

  test('without a daily goal nothing is met', () async {
    final session = await start(testGoal('Tara')..dailyGoal = 0);

    expect(await session.addMala(), isFalse);
    expect(session.dailyGoal, isNull);
    expect(session.dailyGoalMet, isFalse);
  });

  test('today includes earlier sessions', () async {
    final goal = testGoal('Tara')..dailyGoal = 216;
    final earlier = await start(goal);
    await earlier.addMala();

    final session = AccumulationSession(repo, goal);
    addTearDown(session.dispose);
    await session.load();

    expect(session.count, 0);
    expect(session.today, 108);
    expect(await session.addMala(), isTrue);
  });

  test('a typed count replaces the session and cannot be undone', () async {
    final goal = testGoal('Tara', current: 500)..dailyGoal = 300;
    final session = await start(goal);

    await session.addMala();
    expect(await session.replaceCount(300), isTrue);

    expect(goal.currentCount, 800);
    expect(session.count, 300);
    expect(session.canUndo, isFalse);
  });
}
