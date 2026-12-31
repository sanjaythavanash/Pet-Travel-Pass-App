import 'package:flutter/foundation.dart';

import 'pet.dart';

@immutable
class Trip {
  const Trip({
    required this.id,
    required this.petId,
    required this.title,
    required this.destination,
    required this.travelMode,
    required this.startDate,
    required this.endDate,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String petId;
  final String title;
  final String destination;
  final String travelMode;
  final DateTime startDate;
  final DateTime endDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Trip copyWith({
    String? petId,
    String? title,
    String? destination,
    String? travelMode,
    DateTime? startDate,
    DateTime? endDate,
    String? notes,
    bool clearNotes = false,
    DateTime? updatedAt,
  }) {
    return Trip(
      id: id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      destination: destination ?? this.destination,
      travelMode: travelMode ?? this.travelMode,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      notes: clearNotes ? null : (notes ?? this.notes),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'pet_id': petId,
    'title': title,
    'destination': destination,
    'travel_mode': travelMode,
    'start_date': ModelDates.toIsoDate(startDate)!,
    'end_date': ModelDates.toIsoDate(endDate)!,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory Trip.fromMap(Map<String, Object?> map) {
    return Trip(
      id: map['id']! as String,
      petId: map['pet_id']! as String,
      title: map['title']! as String,
      destination: map['destination']! as String,
      travelMode: map['travel_mode']! as String,
      startDate: DateTime.parse(map['start_date']! as String),
      endDate: DateTime.parse(map['end_date']! as String),
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }
}
