import 'package:flutter_test/flutter_test.dart';
import 'package:pettravelpass/core/state/app_controller.dart';
import 'package:pettravelpass/data/database/app_database.dart';
import 'package:pettravelpass/data/models/pet.dart';
import 'package:pettravelpass/data/repositories/health_record_repository.dart';
import 'package:pettravelpass/data/repositories/pet_repository.dart';
import 'package:pettravelpass/data/repositories/preferences_repository.dart';
import 'package:pettravelpass/data/repositories/travel_document_repository.dart';
import 'package:pettravelpass/data/repositories/trip_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test('AppController loads, mutates, and clears local state', () async {
    SharedPreferences.setMockInitialValues({});
    final db = await AppDatabase.openCustom(factory: databaseFactoryFfi);
    addTearDown(db.close);

    final controller = AppController(
      appDatabase: db,
      petRepository: PetRepository(db),
      healthRecordRepository: HealthRecordRepository(db),
      documentRepository: TravelDocumentRepository(db),
      tripRepository: TripRepository(db),
      preferencesRepository: PreferencesRepository(),
    );

    await controller.loadAll();
    expect(controller.hasLoaded, isTrue);
    expect(controller.pets, isEmpty);

    await controller.loadDemoData();
    expect(controller.pets.length, 2);
    expect(controller.trips.length, 1);
    expect(controller.upcomingAlertCount(), greaterThanOrEqualTo(1));

    final now = DateTime.now();
    await controller.savePet(
      Pet(
        id: 'p-new',
        name: 'Coco',
        species: 'Rabbit',
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect(controller.pets.length, 3);

    final firstItem = controller.checklistForTrip('demo-trip-goa').last;
    expect(firstItem.isCompleted, isFalse);
    await controller.toggleChecklistItem(firstItem);
    expect(controller.tripProgress('demo-trip-goa'), closeTo(1.0, 0.001));

    await controller.clearAllLocalData();
    expect(controller.pets, isEmpty);
    expect(controller.trips, isEmpty);
  });
}
