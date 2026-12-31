import 'package:flutter_test/flutter_test.dart';
import 'package:pettravelpass/data/database/app_database.dart';
import 'package:pettravelpass/data/models/checklist_item.dart';
import 'package:pettravelpass/data/models/health_record.dart';
import 'package:pettravelpass/data/models/pet.dart';
import 'package:pettravelpass/data/models/travel_document.dart';
import 'package:pettravelpass/data/models/trip.dart';
import 'package:pettravelpass/data/repositories/health_record_repository.dart';
import 'package:pettravelpass/data/repositories/pet_repository.dart';
import 'package:pettravelpass/data/repositories/travel_document_repository.dart';
import 'package:pettravelpass/data/repositories/trip_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test('repositories perform CRUD and enforce foreign-key cascade', () async {
    final appDb = await AppDatabase.openCustom(factory: databaseFactoryFfi);
    addTearDown(appDb.close);

    final pets = PetRepository(appDb);
    final health = HealthRecordRepository(appDb);
    final docs = TravelDocumentRepository(appDb);
    final trips = TripRepository(appDb);
    final now = DateTime(2026, 12, 31, 10, 0);

    final pet = Pet(
      id: 'p1',
      name: 'Buddy',
      species: 'Dog',
      createdAt: now,
      updatedAt: now,
    );
    await pets.save(pet);
    expect((await pets.getAll()).length, 1);
    expect((await pets.getById('p1'))?.name, 'Buddy');
    expect(await pets.getById('missing'), isNull);

    await pets.save(pet.copyWith(name: 'Buddy Updated', updatedAt: now));
    expect((await pets.getById('p1'))?.name, 'Buddy Updated');

    await health.save(
      HealthRecord(
        id: 'h1',
        petId: 'p1',
        title: 'Rabies',
        category: 'Vaccination',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await docs.save(
      TravelDocument(
        id: 'd1',
        petId: 'p1',
        title: 'Microchip Card',
        category: 'Identity',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await trips.saveTrip(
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
      initialItems: const [
        ChecklistItem(id: 'c1', tripId: 't1', label: 'Pack food'),
      ],
    );

    expect((await health.getAll(petId: 'p1')).length, 1);
    expect((await docs.getAll(petId: 'p1')).length, 1);
    expect((await trips.getAllTrips(petId: 'p1')).length, 1);
    expect((await trips.getChecklistForTrip('t1')).length, 1);

    // Deleting the pet cascades to health records, documents, trips & checklist.
    await pets.delete('p1');
    expect(await pets.getAll(), isEmpty);
    expect(await health.getAll(), isEmpty);
    expect(await docs.getAll(), isEmpty);
    expect(await trips.getAllTrips(), isEmpty);
    expect(await trips.getAllChecklistItems(), isEmpty);
  });
}
