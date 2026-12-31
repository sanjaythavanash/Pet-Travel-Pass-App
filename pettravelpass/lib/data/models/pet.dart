import 'package:flutter/foundation.dart';

/// Shared date parsing/formatting helpers for local serialization.
abstract final class ModelDates {
  static String? toIsoDate(DateTime? value) {
    if (value == null) return null;
    final y = value.year.toString().padLeft(4, '0');
    final m = value.month.toString().padLeft(2, '0');
    final d = value.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? fromIsoDate(Object? value) {
    if (value == null) return null;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static String formatDisplay(DateTime? value, {String fallback = 'Not set'}) {
    return toIsoDate(value) ?? fallback;
  }
}

/// Core pet profile entity stored locally on the device/browser.
@immutable
class Pet {
  const Pet({
    required this.id,
    required this.name,
    required this.species,
    this.breed,
    this.dateOfBirth,
    this.weightKg,
    this.microchipId,
    this.ownerName,
    this.ownerPhone,
    this.photoRef,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String species;
  final String? breed;
  final DateTime? dateOfBirth;
  final double? weightKg;
  final String? microchipId;
  final String? ownerName;
  final String? ownerPhone;
  final String? photoRef;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get ageSummary {
    if (dateOfBirth == null) return 'Age not added';
    final now = DateTime.now();
    var years = now.year - dateOfBirth!.year;
    final hadBirthday =
        now.month > dateOfBirth!.month ||
        (now.month == dateOfBirth!.month && now.day >= dateOfBirth!.day);
    if (!hadBirthday) years -= 1;
    if (years <= 0) {
      final months =
          ((now.year - dateOfBirth!.year) * 12) +
          (now.month - dateOfBirth!.month);
      return months <= 1 ? 'Under 1 month' : '$months months';
    }
    return years == 1 ? '1 year' : '$years years';
  }

  Pet copyWith({
    String? name,
    String? species,
    String? breed,
    bool clearBreed = false,
    DateTime? dateOfBirth,
    bool clearDateOfBirth = false,
    double? weightKg,
    bool clearWeightKg = false,
    String? microchipId,
    bool clearMicrochipId = false,
    String? ownerName,
    bool clearOwnerName = false,
    String? ownerPhone,
    bool clearOwnerPhone = false,
    String? photoRef,
    bool clearPhotoRef = false,
    String? notes,
    bool clearNotes = false,
    DateTime? updatedAt,
  }) {
    return Pet(
      id: id,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: clearBreed ? null : (breed ?? this.breed),
      dateOfBirth: clearDateOfBirth ? null : (dateOfBirth ?? this.dateOfBirth),
      weightKg: clearWeightKg ? null : (weightKg ?? this.weightKg),
      microchipId: clearMicrochipId ? null : (microchipId ?? this.microchipId),
      ownerName: clearOwnerName ? null : (ownerName ?? this.ownerName),
      ownerPhone: clearOwnerPhone ? null : (ownerPhone ?? this.ownerPhone),
      photoRef: clearPhotoRef ? null : (photoRef ?? this.photoRef),
      notes: clearNotes ? null : (notes ?? this.notes),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'species': species,
    'breed': breed,
    'date_of_birth': ModelDates.toIsoDate(dateOfBirth),
    'weight_kg': weightKg,
    'microchip_id': microchipId,
    'owner_name': ownerName,
    'owner_phone': ownerPhone,
    'photo_ref': photoRef,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory Pet.fromMap(Map<String, Object?> map) {
    return Pet(
      id: map['id']! as String,
      name: map['name']! as String,
      species: map['species']! as String,
      breed: map['breed'] as String?,
      dateOfBirth: ModelDates.fromIsoDate(map['date_of_birth']),
      weightKg: (map['weight_kg'] as num?)?.toDouble(),
      microchipId: map['microchip_id'] as String?,
      ownerName: map['owner_name'] as String?,
      ownerPhone: map['owner_phone'] as String?,
      photoRef: map['photo_ref'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }
}
