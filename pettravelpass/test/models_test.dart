import 'package:flutter_test/flutter_test.dart';
import 'package:pettravelpass/data/models/checklist_item.dart';
import 'package:pettravelpass/data/models/health_record.dart';
import 'package:pettravelpass/data/models/pet.dart';
import 'package:pettravelpass/data/models/travel_document.dart';
import 'package:pettravelpass/data/models/trip.dart';

void main() {
  final now = DateTime(2026, 12, 31, 10, 0);

  test('Pet serializes and deserializes cleanly', () {
    final pet = Pet(
      id: 'p1',
      name: 'Buddy',
      species: 'Dog',
      breed: 'Golden Retriever',
      dateOfBirth: DateTime(2023, 5, 12),
      weightKg: 29.5,
      microchipId: '985112000123456',
      ownerName: 'Aarav',
      ownerPhone: '9876543210',
      notes: 'Good traveler',
      createdAt: now,
      updatedAt: now,
    );

    final restored = Pet.fromMap(pet.toMap());
    expect(restored.id, pet.id);
    expect(restored.name, pet.name);
    expect(restored.breed, pet.breed);
    expect(restored.weightKg, pet.weightKg);
    expect(restored.dateOfBirth, DateTime(2023, 5, 12));
  });

  test('HealthRecord expiry evaluation and round-trip', () {
    final record = HealthRecord(
      id: 'h1',
      petId: 'p1',
      title: 'Rabies',
      category: 'Vaccination',
      recordDate: DateTime(2026, 1, 10),
      expiryDate: DateTime(2027, 1, 15),
      createdAt: now,
      updatedAt: now,
    );

    final restored = HealthRecord.fromMap(record.toMap());
    expect(restored.statusAt(now), ExpiryStatus.dueSoon);
    expect(restored.statusAt(DateTime(2027, 2, 1)), ExpiryStatus.expired);
    expect(restored.statusAt(DateTime(2026, 6, 1)), ExpiryStatus.valid);
  });

  test('TravelDocument, Trip, and ChecklistItem round-trip cleanly', () {
    final doc = TravelDocument(
      id: 'd1',
      petId: 'p1',
      title: 'Microchip Card',
      category: 'Identity',
      createdAt: now,
      updatedAt: now,
    );
    expect(
      TravelDocument.fromMap(doc.toMap()).statusAt(now),
      ExpiryStatus.noExpiry,
    );

    final trip = Trip(
      id: 't1',
      petId: 'p1',
      title: 'Goa Trip',
      destination: 'Goa',
      travelMode: 'Car',
      startDate: DateTime(2027, 1, 18),
      endDate: DateTime(2027, 1, 21),
      createdAt: now,
      updatedAt: now,
    );
    expect(Trip.fromMap(trip.toMap()).destination, 'Goa');

    const item = ChecklistItem(
      id: 'c1',
      tripId: 't1',
      label: 'Pack water bowl',
      isCompleted: true,
      sortOrder: 2,
    );
    final restoredItem = ChecklistItem.fromMap(item.toMap());
    expect(restoredItem.isCompleted, isTrue);
    expect(restoredItem.sortOrder, 2);
  });
}
