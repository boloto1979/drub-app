import 'package:flutter/foundation.dart';

import '../data/models/accumulation_record.dart';
import '../data/models/practice_goal.dart';
import '../data/repositories/practice_repository.dart';

class AccumulationSession extends ChangeNotifier {
  AccumulationSession(this._repository, this.goal);

  final PracticeRepository _repository;
  final PracticeGoal goal;

  int _count = 0;
  int _today = 0;
  AccumulationRecord? _last;
  Future<void> _pending = Future.value();
  bool _disposed = false;

  int get count => _count;

  int get today => _today;

  bool get canUndo => _last != null;

  int? get dailyGoal {
    final daily = goal.dailyGoal;
    return daily == null || daily <= 0 ? null : daily;
  }

  bool get dailyGoalMet {
    final daily = dailyGoal;
    return daily != null && _today >= daily;
  }

  Future<void> load() => _inOrder(_refresh);

  Future<bool> addMala() => _inOrder(() async {
        final metBefore = dailyGoalMet;
        final record = await _repository.addAccumulation(goal, goal.malaSize);
        _last = record;
        _count += record.count;
        await _refresh();
        return dailyGoalMet && !metBefore;
      });

  Future<void> undo() => _inOrder(() async {
        final record = _last;
        if (record == null) return;
        await _repository.undoAccumulation(goal, record);
        _last = null;
        _count -= record.count;
        await _refresh();
      });

  Future<bool> replaceCount(int count) => _inOrder(() async {
        if (count == _count) return false;
        final metBefore = dailyGoalMet;
        await _repository.setAccumulation(
          goal,
          goal.currentCount + count - _count,
        );
        _last = null;
        _count = count;
        await _refresh();
        return dailyGoalMet && !metBefore;
      });

  Future<void> _refresh() async {
    final today = await _repository.getTodayCount(goal.id);
    _today = today < 0 ? 0 : today;
    if (!_disposed) notifyListeners();
  }

  Future<T> _inOrder<T>(Future<T> Function() action) {
    final result = _pending.then((_) => action());
    _pending = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
