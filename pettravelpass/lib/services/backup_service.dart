import 'dart:convert';

import '../data/models/checklist_item.dart';
import '../data/models/health_record.dart';
import '../data/models/pet.dart';
import '../data/models/travel_document.dart';
import '../data/models/trip.dart';

class BackupValidationException implements Exception {
  const BackupValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class BackupSnapshot {
  const BackupSnapshot({
    required this.schemaVersion,
    required this.exportedAt,
    required this.pets,
    required this.healthRecords,
    required this.documents,
    required this.trips,
    required this.checklistItems,
  });

  final int schemaVersion;
  final DateTime exportedAt;
  final List<Pet> pets;
  final List<HealthRecord> healthRecords;
  final List<TravelDocument> documents;
  final List<Trip> trips;
  final List<ChecklistItem> checklistItems;
}

/// Offline JSON backup/restore serializer and validator for Android & Web.
abstract final class BackupService {
  static const int currentSchemaVersion = 1;
  static const String formatId = 'pettravelpass-backup';

  static String encode({
    required List<Pet> pets,
    required List<HealthRecord> healthRecords,
    required List<TravelDocument> documents,
    required List<Trip> trips,
    required List<ChecklistItem> checklistItems,
  }) {
    final payload = <String, Object?>{
      'format': formatId,
      'schema_version': currentSchemaVersion,
      'exported_at': DateTime.now().toIso8601String(),
      'pets': pets.map((e) => e.toMap()).toList(),
      'health_records': healthRecords.map((e) => e.toMap()).toList(),
      'travel_documents': documents.map((e) => e.toMap()).toList(),
      'trips': trips.map((e) => e.toMap()).toList(),
      'checklist_items': checklistItems.map((e) => e.toMap()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static BackupSnapshot decodeAndValidate(String rawJson) {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (e) {
      throw BackupValidationException('Invalid JSON format: ${e.message}');
    }

    if (decoded is! Map<String, Object?>) {
      throw const BackupValidationException(
        'Backup file must contain a JSON object.',
      );
    }
    if (decoded['format'] != formatId) {
      throw const BackupValidationException(
        'Unrecognized backup format (expected "pettravelpass-backup").',
      );
    }
    final version = decoded['schema_version'];
    if (version is! int || version < 1 || version > currentSchemaVersion) {
      throw BackupValidationException(
        'Unsupported backup schema version: $version.',
      );
    }

    final map = decoded;
    List<T> parseList<T>(String key, T Function(Map<String, Object?>) fromMap) {
      final raw = map[key];
      if (raw == null) return const [];
      if (raw is! List) {
        throw BackupValidationException('Field "$key" must be a JSON list.');
      }
      final results = <T>[];
      for (final entry in raw) {
        if (entry is! Map<String, Object?>) {
          throw BackupValidationException(
            'Each item in "$key" must be a JSON object.',
          );
        }
        try {
          results.add(fromMap(entry));
        } catch (e) {
          throw BackupValidationException('Invalid record in "$key": $e');
        }
      }
      return results;
    }

    final exportedRaw = decoded['exported_at'];
    final exportedAt = exportedRaw is String
        ? (DateTime.tryParse(exportedRaw) ?? DateTime.now())
        : DateTime.now();

    final pets = parseList('pets', Pet.fromMap);
    final petIds = pets.map((p) => p.id).toSet();
    final healthRecords = parseList('health_records', HealthRecord.fromMap);
    final documents = parseList('travel_documents', TravelDocument.fromMap);
    final trips = parseList('trips', Trip.fromMap);
    final tripIds = trips.map((t) => t.id).toSet();
    final checklistItems = parseList('checklist_items', ChecklistItem.fromMap);

    for (final hr in healthRecords) {
      if (!petIds.contains(hr.petId)) {
        throw BackupValidationException(
          'Health record "${hr.title}" references missing pet "${hr.petId}".',
        );
      }
    }
    for (final doc in documents) {
      if (!petIds.contains(doc.petId)) {
        throw BackupValidationException(
          'Document "${doc.title}" references missing pet "${doc.petId}".',
        );
      }
    }
    for (final trip in trips) {
      if (!petIds.contains(trip.petId)) {
        throw BackupValidationException(
          'Trip "${trip.title}" references missing pet "${trip.petId}".',
        );
      }
    }
    for (final item in checklistItems) {
      if (!tripIds.contains(item.tripId)) {
        throw BackupValidationException(
          'Checklist item "${item.label}" references missing trip "${item.tripId}".',
        );
      }
    }

    return BackupSnapshot(
      schemaVersion: version,
      exportedAt: exportedAt,
      pets: pets,
      healthRecords: healthRecords,
      documents: documents,
      trips: trips,
      checklistItems: checklistItems,
    );
  }
}
