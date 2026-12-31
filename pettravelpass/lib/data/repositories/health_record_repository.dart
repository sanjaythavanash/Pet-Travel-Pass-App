import 'package:sqflite_common/sqflite.dart';

import '../database/app_database.dart';
import '../models/health_record.dart';
import 'storage_exception.dart';

class HealthRecordRepository {
  HealthRecordRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<HealthRecord>> getAll({String? petId}) async {
    try {
      final rows = await _appDatabase.database.query(
        'health_records',
        where: petId == null ? null : 'pet_id = ?',
        whereArgs: petId == null ? null : [petId],
        orderBy: 'COALESCE(expiry_date, record_date, created_at) ASC',
      );
      return rows.map(HealthRecord.fromMap).toList();
    } catch (error) {
      throw StorageException('Failed to load health records.', error);
    }
  }

  Future<HealthRecord?> getById(String id) async {
    try {
      final rows = await _appDatabase.database.query(
        'health_records',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return HealthRecord.fromMap(rows.single);
    } catch (error) {
      throw StorageException('Failed to load health record "$id".', error);
    }
  }

  Future<void> save(HealthRecord record) async {
    try {
      await _appDatabase.database.insert(
        'health_records',
        record.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (error) {
      throw StorageException(
        'Failed to save health record "${record.title}".',
        error,
      );
    }
  }

  Future<void> delete(String id) async {
    try {
      await _appDatabase.database.delete(
        'health_records',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (error) {
      throw StorageException('Failed to delete health record "$id".', error);
    }
  }
}
