import 'package:sqflite_common/sqflite.dart';

import 'database_factory_stub.dart'
    if (dart.library.io) 'database_factory_io.dart'
    if (dart.library.js_interop) 'database_factory_web.dart';

/// Cross-platform offline SQLite database for PetTravelPass.
///
/// Uses `sqflite` natively on Android and `sqflite_common_ffi_web` (SQLite WASM
/// + IndexedDB) on Web. No external database service is used.
class AppDatabase {
  AppDatabase._({required this.factory, required this.dbPath});

  static const String defaultFileName = 'pettravelpass.db';
  static const int currentVersion = 1;

  final DatabaseFactory factory;
  final String dbPath;
  Database? _database;

  static AppDatabase? _shared;

  static Future<AppDatabase> openDefault() async {
    if (_shared != null) {
      await _shared!.open();
      return _shared!;
    }
    final dbPath = await resolveDatabasePath(defaultFileName);
    final instance = AppDatabase._(
      factory: createPlatformDatabaseFactory(),
      dbPath: dbPath,
    );
    await instance.open();
    _shared = instance;
    return instance;
  }

  /// Creates an isolated database instance (ideal for deterministic tests).
  static Future<AppDatabase> openCustom({
    required DatabaseFactory factory,
    String path = inMemoryDatabasePath,
    int version = currentVersion,
  }) async {
    final instance = AppDatabase._(factory: factory, dbPath: path);
    await instance.open(version: version);
    return instance;
  }

  Database get database {
    final db = _database;
    if (db == null || !db.isOpen) {
      throw StateError('AppDatabase has not been opened yet.');
    }
    return db;
  }

  Future<Database> open({int version = currentVersion}) async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: _onConfigure,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
    return _database!;
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }

  Future<void> clearAllData() async {
    final db = database;
    await db.transaction((txn) async {
      await txn.delete('checklist_items');
      await txn.delete('trips');
      await txn.delete('travel_documents');
      await txn.delete('health_records');
      await txn.delete('pets');
    });
  }

  static Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> _onCreate(Database db, int version) async {
    await _createV1Tables(db);
    await _createIndexes(db);
  }

  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Non-destructive incremental migrations are added here as schema evolves.
    if (oldVersion < 1 && newVersion >= 1) {
      await _createV1Tables(db);
      await _createIndexes(db);
    }
  }

  static Future<void> _createV1Tables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pets (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        species TEXT NOT NULL,
        breed TEXT,
        date_of_birth TEXT,
        weight_kg REAL,
        microchip_id TEXT,
        owner_name TEXT,
        owner_phone TEXT,
        photo_ref TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS health_records (
        id TEXT PRIMARY KEY,
        pet_id TEXT NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        record_date TEXT,
        expiry_date TEXT,
        clinic_name TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS travel_documents (
        id TEXT PRIMARY KEY,
        pet_id TEXT NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        issued_date TEXT,
        expiry_date TEXT,
        attachment_name TEXT,
        attachment_ref TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS trips (
        id TEXT PRIMARY KEY,
        pet_id TEXT NOT NULL,
        title TEXT NOT NULL,
        destination TEXT NOT NULL,
        travel_mode TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (pet_id) REFERENCES pets(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS checklist_items (
        id TEXT PRIMARY KEY,
        trip_id TEXT NOT NULL,
        label TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE
      )
    ''');
  }

  static Future<void> _createIndexes(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_health_records_pet_id ON health_records(pet_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_travel_documents_pet_id ON travel_documents(pet_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_trips_pet_id ON trips(pet_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_checklist_items_trip_id ON checklist_items(trip_id)',
    );
  }
}
