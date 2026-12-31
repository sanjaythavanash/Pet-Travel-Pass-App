import 'package:flutter_test/flutter_test.dart';
import 'package:pettravelpass/data/models/checklist_item.dart';
import 'package:pettravelpass/data/models/health_record.dart';
import 'package:pettravelpass/data/models/pet.dart';
import 'package:pettravelpass/data/models/travel_document.dart';
import 'package:pettravelpass/data/models/trip.dart';
import 'package:pettravelpass/services/backup_service.dart';

void main() {
  final now = DateTime(2026, 12, 31, 10, 0);

  test('BackupService exports and validates a full snapshot', () {
    final json = BackupService.encode(
      pets: [
        Pet(
          id: 'p1',
          name: 'Buddy',
          species: 'Dog',
          createdAt: now,
          updatedAt: now,
        ),
      ],
      healthRecords: [
        HealthRecord(
          id: 'h1',
          petId: 'p1',
          title: 'Rabies',
          category: 'Vaccination',
          createdAt: now,
          updatedAt: now,
        ),
      ],
      documents: [
        TravelDocument(
          id: 'd1',
          petId: 'p1',
          title: 'Certificate',
          category: 'Certificate',
          createdAt: now,
          updatedAt: now,
        ),
      ],
      trips: [
        Trip(
          id: 't1',
          petId: 'p1',
          title: 'Goa',
          destination: 'Goa',
          travelMode: 'Car',
          startDate: DateTime(2027, 1, 18),
          endDate: DateTime(2027, 1, 21),
          createdAt: now,
          updatedAt: now,
        ),
      ],
      checklistItems: const [
        ChecklistItem(id: 'c1', tripId: 't1', label: 'Pack water bowl'),
      ],
    );

    final snapshot = BackupService.decodeAndValidate(json);
    expect(snapshot.pets.single.name, 'Buddy');
    expect(snapshot.healthRecords.length, 1);
    expect(snapshot.documents.length, 1);
    expect(snapshot.trips.length, 1);
    expect(snapshot.checklistItems.length, 1);
  });

  test('BackupService rejects corrupted or orphaned payloads', () {
    expect(
      () => BackupService.decodeAndValidate('not json'),
      throwsA(isA<BackupValidationException>()),
    );
    expect(
      () => BackupService.decodeAndValidate('{"format":"other"}'),
      throwsA(isA<BackupValidationException>()),
    );
    final orphaned = '''
    {
      "format": "pettravelpass-backup",
      "schema_version": 1,
      "pets": [],
      "health_records": [{
        "id": "h1",
        "pet_id": "missing",
        "title": "Rabies",
        "category": "Vaccination",
        "created_at": "2026-12-31T10:00:00.000",
        "updated_at": "2026-12-31T10:00:00.000"
      }]
    }
    ''';
    expect(
      () => BackupService.decodeAndValidate(orphaned),
      throwsA(isA<BackupValidationException>()),
    );
  });
}
