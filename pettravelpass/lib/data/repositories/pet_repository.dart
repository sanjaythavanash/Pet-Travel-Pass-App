import 'package:sqflite_common/sqflite.dart';

import '../database/app_database.dart';
import '../models/pet.dart';
import 'storage_exception.dart';

class PetRepository {
  PetRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<Pet>> getAll() async {
    try {
      final rows = await _appDatabase.database.query(
        'pets',
        orderBy: 'LOWER(name) ASC',
      );
      return rows.map(Pet.fromMap).toList();
    } catch (error) {
      throw StorageException('Failed to load pets.', error);
    }
  }

  Future<Pet?> getById(String id) async {
    try {
      final rows = await _appDatabase.database.query(
        'pets',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return Pet.fromMap(rows.single);
    } catch (error) {
      throw StorageException('Failed to load pet "$id".', error);
    }
  }

  Future<void> save(Pet pet) async {
    try {
      await _appDatabase.database.insert(
        'pets',
        pet.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (error) {
      throw StorageException('Failed to save pet "${pet.name}".', error);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _appDatabase.database.delete(
        'pets',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (error) {
      throw StorageException('Failed to delete pet "$id".', error);
    }
  }
}
