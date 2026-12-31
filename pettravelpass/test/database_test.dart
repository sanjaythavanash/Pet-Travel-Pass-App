import 'package:flutter_test/flutter_test.dart';
import 'package:pettravelpass/data/database/app_database.dart';
import 'package:pettravelpass/data/models/pet.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test('opens in-memory database and performs minimal create/read', () async {
    final appDb = await AppDatabase.openCustom(factory: databaseFactoryFfi);
    addTearDown(appDb.close);

    final now = DateTime(2026, 12, 31, 12, 0);
    final pet = Pet(
      id: 'pet-test-1',
      name: 'Buddy',
      species: 'Dog',
      createdAt: now,
      updatedAt: now,
    );

    await appDb.database.insert('pets', pet.toMap());
    final rows = await appDb.database.query('pets');
    expect(rows.length, 1);
    expect(Pet.fromMap(rows.single).name, 'Buddy');
  });
}
