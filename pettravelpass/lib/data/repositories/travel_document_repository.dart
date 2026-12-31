import 'package:sqflite_common/sqflite.dart';

import '../database/app_database.dart';
import '../models/travel_document.dart';
import 'storage_exception.dart';

class TravelDocumentRepository {
  TravelDocumentRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<TravelDocument>> getAll({String? petId}) async {
    try {
      final rows = await _appDatabase.database.query(
        'travel_documents',
        where: petId == null ? null : 'pet_id = ?',
        whereArgs: petId == null ? null : [petId],
        orderBy: 'COALESCE(expiry_date, issued_date, created_at) ASC',
      );
      return rows.map(TravelDocument.fromMap).toList();
    } catch (error) {
      throw StorageException('Failed to load travel documents.', error);
    }
  }

  Future<TravelDocument?> getById(String id) async {
    try {
      final rows = await _appDatabase.database.query(
        'travel_documents',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return TravelDocument.fromMap(rows.single);
    } catch (error) {
      throw StorageException('Failed to load travel document "$id".', error);
    }
  }

  Future<void> save(TravelDocument document) async {
    try {
      await _appDatabase.database.insert(
        'travel_documents',
        document.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (error) {
      throw StorageException(
        'Failed to save travel document "${document.title}".',
        error,
      );
    }
  }

  Future<void> delete(String id) async {
    try {
      await _appDatabase.database.delete(
        'travel_documents',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (error) {
      throw StorageException('Failed to delete travel document "$id".', error);
    }
  }
}
