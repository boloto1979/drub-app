import '../../../data/models/practice_goal.dart';

class PracticeFormValues {
  const PracticeFormValues({
    required this.name,
    required this.targetCount,
    required this.currentCount,
    required this.malaSize,
    required this.dailyGoal,
    required this.imagePath,
    required this.groupId,
  });

  final String name;
  final int targetCount;
  final int currentCount;
  final int malaSize;
  final int? dailyGoal;
  final String? imagePath;
  final int? groupId;

  void applyTo(PracticeGoal goal) {
    final now = DateTime.now();
    goal
      ..practiceName = name
      ..targetCount = targetCount
      ..currentCount = currentCount
      ..malaSize = malaSize
      ..dailyGoal = dailyGoal
      ..imagePath = imagePath
      ..groupId = groupId
      ..completedAt =
          currentCount >= targetCount ? goal.completedAt ?? now : null;
    if (currentCount > 0) goal.lastAccumulatedAt ??= now;
  }
}
