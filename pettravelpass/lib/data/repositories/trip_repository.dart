import 'package:sqflite_common/sqflite.dart';

import '../database/app_database.dart';
import '../models/checklist_item.dart';
import '../models/trip.dart';
import 'storage_exception.dart';

class TripRepository {
  TripRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<Trip>> getAllTrips({String? petId}) async {
    try {
      final rows = await _appDatabase.database.query(
        'trips',
        where: petId == null ? null : 'pet_id = ?',
        whereArgs: petId == null ? null : [petId],
        orderBy: 'start_date ASC',
      );
      return rows.map(Trip.fromMap).toList();
    } catch (error) {
      throw StorageException('Failed to load trips.', error);
    }
  }

  Future<Trip?> getTripById(String id) async {
    try {
      final rows = await _appDatabase.database.query(
        'trips',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return Trip.fromMap(rows.single);
    } catch (error) {
      throw StorageException('Failed to load trip "$id".', error);
    }
  }

  Future<void> saveTrip(Trip trip, {List<ChecklistItem>? initialItems}) async {
    try {
      await _appDatabase.database.transaction((txn) async {
        await txn.insert(
          'trips',
          trip.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        if (initialItems != null && initialItems.isNotEmpty) {
          for (final item in initialItems) {
            await txn.insert(
              'checklist_items',
              item.toMap(),
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        }
      });
    } catch (error) {
      throw StorageException('Failed to save trip "${trip.title}".', error);
    }
  }

  Future<void> deleteTrip(String id) async {
    try {
      await _appDatabase.database.delete(
        'trips',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (error) {
      throw StorageException('Failed to delete trip "$id".', error);
    }
  }

  Future<List<ChecklistItem>> getAllChecklistItems() async {
    try {
      final rows = await _appDatabase.database.query(
        'checklist_items',
        orderBy: 'sort_order ASC, label ASC',
      );
      return rows.map(ChecklistItem.fromMap).toList();
    } catch (error) {
      throw StorageException('Failed to load checklist items.', error);
    }
  }

  Future<List<ChecklistItem>> getChecklistForTrip(String tripId) async {
    try {
      final rows = await _appDatabase.database.query(
        'checklist_items',
        where: 'trip_id = ?',
        whereArgs: [tripId],
        orderBy: 'sort_order ASC, label ASC',
      );
      return rows.map(ChecklistItem.fromMap).toList();
    } catch (error) {
      throw StorageException(
        'Failed to load checklist for trip "$tripId".',
        error,
      );
    }
  }

  Future<void> saveChecklistItem(ChecklistItem item) async {
    try {
      await _appDatabase.database.insert(
        'checklist_items',
        item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (error) {
      throw StorageException('Failed to save checklist item.', error);
    }
  }

  Future<void> deleteChecklistItem(String id) async {
    try {
      await _appDatabase.database.delete(
        'checklist_items',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (error) {
      throw StorageException('Failed to delete checklist item.', error);
    }
  }
}
