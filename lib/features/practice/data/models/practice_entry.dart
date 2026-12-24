import 'package:isar/isar.dart';

part 'practice_entry.g.dart';

@collection
class PracticeEntry {
  Id id = Isar.autoIncrement;

  /// Owning [PracticeGoal]. Null only on entries recorded before this field
  /// existed that could not be matched to a practice.
  @Index()
  int? goalId;

  /// Name of the practice when the entry was recorded.
  late String practiceName;

  late int count;

  @Index()
  late DateTime date;

  String? notes;
}
