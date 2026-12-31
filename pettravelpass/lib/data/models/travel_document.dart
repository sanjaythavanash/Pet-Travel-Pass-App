import 'package:flutter/foundation.dart';

import 'health_record.dart';
import 'pet.dart';

@immutable
class TravelDocument {
  const TravelDocument({
    required this.id,
    required this.petId,
    required this.title,
    required this.category,
    this.issuedDate,
    this.expiryDate,
    this.attachmentName,
    this.attachmentRef,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String petId;
  final String title;
  final String category;
  final DateTime? issuedDate;
  final DateTime? expiryDate;
  final String? attachmentName;
  final String? attachmentRef;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  ExpiryStatus statusAt([DateTime? now]) =>
      evaluateExpiry(expiryDate, now: now);

  TravelDocument copyWith({
    String? petId,
    String? title,
    String? category,
    DateTime? issuedDate,
    bool clearIssuedDate = false,
    DateTime? expiryDate,
    bool clearExpiryDate = false,
    String? attachmentName,
    bool clearAttachmentName = false,
    String? attachmentRef,
    bool clearAttachmentRef = false,
    String? notes,
    bool clearNotes = false,
    DateTime? updatedAt,
  }) {
    return TravelDocument(
      id: id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      category: category ?? this.category,
      issuedDate: clearIssuedDate ? null : (issuedDate ?? this.issuedDate),
      expiryDate: clearExpiryDate ? null : (expiryDate ?? this.expiryDate),
      attachmentName: clearAttachmentName
          ? null
          : (attachmentName ?? this.attachmentName),
      attachmentRef: clearAttachmentRef
          ? null
          : (attachmentRef ?? this.attachmentRef),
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
    'issued_date': ModelDates.toIsoDate(issuedDate),
    'expiry_date': ModelDates.toIsoDate(expiryDate),
    'attachment_name': attachmentName,
    'attachment_ref': attachmentRef,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory TravelDocument.fromMap(Map<String, Object?> map) {
    return TravelDocument(
      id: map['id']! as String,
      petId: map['pet_id']! as String,
      title: map['title']! as String,
      category: map['category']! as String,
      issuedDate: ModelDates.fromIsoDate(map['issued_date']),
      expiryDate: ModelDates.fromIsoDate(map['expiry_date']),
      attachmentName: map['attachment_name'] as String?,
      attachmentRef: map['attachment_ref'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }
}
