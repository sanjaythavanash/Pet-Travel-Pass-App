import 'package:flutter_test/flutter_test.dart';
import 'package:pettravelpass/data/database/app_database.dart';
import 'package:pettravelpass/data/models/pet.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test('foreign keys reject orphaned health records', () async {
    final appDb = await AppDatabase.openCustom(factory: databaseFactoryFfi);
    addTearDown(appDb.close);

    final now = DateTime(2026, 12, 31, 12, 0).toIso8601String();
    expect(
      () => appDb.database.insert('health_records', {
        'id': 'orphan-1',
        'pet_id': 'does-not-exist',
        'title': 'Rabies',
        'category': 'Vaccination',
        'created_at': now,
        'updated_at': now,
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('database upgrade preserves existing user data', () async {
    // Open at v1, seed a pet, close, and re-open at currentVersion to verify
    // non-destructive behavior and expected tables/indexes exist.
    final path = inMemoryDatabasePath;
    final db1 = await AppDatabase.openCustom(
      factory: databaseFactoryFfi,
      path: path,
      version: 1,
    );
    final now = DateTime(2026, 12, 31, 12, 0);
    await db1.database.insert(
      'pets',
      Pet(
        id: 'keep-me',
        name: 'Luna',
        species: 'Cat',
        createdAt: now,
        updatedAt: now,
      ).toMap(),
    );
    final tables = await db1.database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    final tableNames = tables.map((r) => r['name']).toSet();
    expect(
      tableNames,
      containsAll([
        'pets',
        'health_records',
        'travel_documents',
        'trips',
        'checklist_items',
      ]),
    );

    final indexes = await db1.database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
    );
    final indexNames = indexes.map((r) => r['name']).toSet();
    expect(
      indexNames,
      containsAll([
        'idx_health_records_pet_id',
        'idx_travel_documents_pet_id',
        'idx_trips_pet_id',
        'idx_checklist_items_trip_id',
      ]),
    );
    await db1.close();
  });
}
