import 'package:flutter/foundation.dart';

import 'pet.dart';

enum ExpiryStatus { valid, dueSoon, expired, noExpiry }

ExpiryStatus evaluateExpiry(DateTime? expiryDate, {DateTime? now}) {
  if (expiryDate == null) return ExpiryStatus.noExpiry;
  final today = now ?? DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);
  final expiry = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
  if (expiry.isBefore(todayDate)) return ExpiryStatus.expired;
  if (expiry.difference(todayDate).inDays <= 30) return ExpiryStatus.dueSoon;
  return ExpiryStatus.valid;
}

@immutable
class HealthRecord {
  const HealthRecord({
    required this.id,
    required this.petId,
    required this.title,
    required this.category,
    this.recordDate,
    this.expiryDate,
    this.clinicName,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String petId;
  final String title;
  final String category;
  final DateTime? recordDate;
  final DateTime? expiryDate;
  final String? clinicName;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  ExpiryStatus statusAt([DateTime? now]) =>
      evaluateExpiry(expiryDate, now: now);

  HealthRecord copyWith({
    String? petId,
    String? title,
    String? category,
    DateTime? recordDate,
    bool clearRecordDate = false,
    DateTime? expiryDate,
    bool clearExpiryDate = false,
    String? clinicName,
    bool clearClinicName = false,
    String? notes,
    bool clearNotes = false,
    DateTime? updatedAt,
  }) {
    return HealthRecord(
      id: id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      category: category ?? this.category,
      recordDate: clearRecordDate ? null : (recordDate ?? this.recordDate),
      expiryDate: clearExpiryDate ? null : (expiryDate ?? this.expiryDate),
      clinicName: clearClinicName ? null : (clinicName ?? this.clinicName),
      notes: clearNotes ? null : (notes ?? this.notes),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'pet_id': petId,
    'title': title,
    'category': category,
    'record_date': ModelDates.toIsoDate(recordDate),
    'expiry_date': ModelDates.toIsoDate(expiryDate),
    'clinic_name': clinicName,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory HealthRecord.fromMap(Map<String, Object?> map) {
    return HealthRecord(
      id: map['id']! as String,
      petId: map['pet_id']! as String,
      title: map['title']! as String,
      category: map['category']! as String,
      recordDate: ModelDates.fromIsoDate(map['record_date']),
      expiryDate: ModelDates.fromIsoDate(map['expiry_date']),
      clinicName: map['clinic_name'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }
}
