import '../../../practice/data/models/practice_goal.dart';
import '../backup_codec.dart';

class FoundBackup {
  const FoundBackup({
    required this.backups,
    required this.practices,
    required this.savedAt,
  });

  final List<Json> backups;
  final List<PracticeGoal> practices;
  final DateTime savedAt;

  int get total =>
      practices.fold(0, (sum, practice) => sum + practice.currentCount);
}
