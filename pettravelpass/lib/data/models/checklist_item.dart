import 'package:flutter/foundation.dart';

@immutable
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.tripId,
    required this.label,
    this.isCompleted = false,
    this.sortOrder = 0,
  });

  final String id;
  final String tripId;
  final String label;
  final bool isCompleted;
  final int sortOrder;

  ChecklistItem copyWith({String? label, bool? isCompleted, int? sortOrder}) {
    return ChecklistItem(
      id: id,
      tripId: tripId,
      label: label ?? this.label,
      isCompleted: isCompleted ?? this.isCompleted,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'trip_id': tripId,
    'label': label,
    'is_completed': isCompleted ? 1 : 0,
    'sort_order': sortOrder,
  };

  factory ChecklistItem.fromMap(Map<String, Object?> map) {
    final completedRaw = map['is_completed'];
    final isDone = completedRaw == true || completedRaw == 1;
    return ChecklistItem(
      id: map['id']! as String,
      tripId: map['trip_id']! as String,
      label: map['label']! as String,
      isCompleted: isDone,
      sortOrder: (map['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}
