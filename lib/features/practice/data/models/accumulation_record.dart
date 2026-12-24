class AccumulationRecord {
  final int entryId;
  final int count;
  final DateTime? accumulatedBefore;
  final DateTime? completedBefore;

  const AccumulationRecord({
    required this.entryId,
    required this.count,
    required this.accumulatedBefore,
    required this.completedBefore,
  });
}
