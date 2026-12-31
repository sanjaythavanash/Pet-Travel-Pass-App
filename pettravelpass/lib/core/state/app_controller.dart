import 'package:material_ui/material_ui.dart';

import '../../data/database/app_database.dart';
import '../../data/models/checklist_item.dart';
import '../../data/models/health_record.dart';
import '../../data/models/pet.dart';
import '../../data/models/travel_document.dart';
import '../../data/models/trip.dart';
import '../../data/repositories/health_record_repository.dart';
import '../../data/repositories/pet_repository.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../data/repositories/travel_document_repository.dart';
import '../../data/repositories/trip_repository.dart';

/// Centralized, testable app state connected to local offline repositories.
class AppController extends ChangeNotifier {
  AppController({
    required this.appDatabase,
    required this.petRepository,
    required this.healthRecordRepository,
    required this.documentRepository,
    required this.tripRepository,
    required this.preferencesRepository,
  });

  final AppDatabase appDatabase;
  final PetRepository petRepository;
  final HealthRecordRepository healthRecordRepository;
  final TravelDocumentRepository documentRepository;
  final TripRepository tripRepository;
  final PreferencesRepository preferencesRepository;

  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;
  ThemeMode _themeMode = ThemeMode.system;

  List<Pet> _pets = const [];
  List<HealthRecord> _healthRecords = const [];
  List<TravelDocument> _documents = const [];
  List<Trip> _trips = const [];
  List<ChecklistItem> _checklistItems = const [];

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;
  ThemeMode get themeMode => _themeMode;

  List<Pet> get pets => _pets;
  List<HealthRecord> get healthRecords => _healthRecords;
  List<TravelDocument> get documents => _documents;
  List<Trip> get trips => _trips;
  List<ChecklistItem> get checklistItems => _checklistItems;

  static Future<AppController> createDefault() async {
    final db = await AppDatabase.openDefault();
    final controller = AppController(
      appDatabase: db,
      petRepository: PetRepository(db),
      healthRecordRepository: HealthRecordRepository(db),
      documentRepository: TravelDocumentRepository(db),
      tripRepository: TripRepository(db),
      preferencesRepository: PreferencesRepository(),
    );
    await controller.loadAll();
    return controller;
  }

  String petNameById(String petId) {
    for (final pet in _pets) {
      if (pet.id == petId) return pet.name;
    }
    return 'Unknown pet';
  }

  List<ChecklistItem> checklistForTrip(String tripId) {
    return _checklistItems.where((item) => item.tripId == tripId).toList();
  }

  double tripProgress(String tripId) {
    final items = checklistForTrip(tripId);
    if (items.isEmpty) return 0;
    final done = items.where((i) => i.isCompleted).length;
    return done / items.length;
  }

  int upcomingAlertCount([DateTime? now]) {
    var count = 0;
    for (final record in _healthRecords) {
      final status = record.statusAt(now);
      if (status == ExpiryStatus.dueSoon || status == ExpiryStatus.expired) {
        count++;
      }
    }
    for (final doc in _documents) {
      final status = doc.statusAt(now);
      if (status == ExpiryStatus.dueSoon || status == ExpiryStatus.expired) {
        count++;
      }
    }
    return count;
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _themeMode = await preferencesRepository.loadThemeMode();
      await _refreshEntities();
      _hasLoaded = true;
    } catch (error) {
      _errorMessage = 'Could not load local data: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _refreshEntities() async {
    _pets = await petRepository.getAll();
    _healthRecords = await healthRecordRepository.getAll();
    _documents = await documentRepository.getAll();
    _trips = await tripRepository.getAllTrips();
    _checklistItems = await tripRepository.getAllChecklistItems();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    try {
      await preferencesRepository.saveThemeMode(mode);
    } catch (error) {
      _errorMessage = 'Could not save theme preference: $error';
      notifyListeners();
    }
  }

  Future<void> savePet(Pet pet) async {
    await petRepository.save(pet);
    await _refreshEntities();
    notifyListeners();
  }

  Future<void> deletePet(String id) async {
    await petRepository.delete(id);
    await _refreshEntities();
    notifyListeners();
  }

  Future<void> saveHealthRecord(HealthRecord record) async {
    await healthRecordRepository.save(record);
    await _refreshEntities();
    notifyListeners();
  }

  Future<void> deleteHealthRecord(String id) async {
    await healthRecordRepository.delete(id);
    await _refreshEntities();
    notifyListeners();
  }

  Future<void> saveDocument(TravelDocument document) async {
    await documentRepository.save(document);
    await _refreshEntities();
    notifyListeners();
  }

  Future<void> deleteDocument(String id) async {
    await documentRepository.delete(id);
    await _refreshEntities();
    notifyListeners();
  }

  Future<void> saveTrip(Trip trip, {List<ChecklistItem>? initialItems}) async {
    await tripRepository.saveTrip(trip, initialItems: initialItems);
    await _refreshEntities();
    notifyListeners();
  }

  Future<void> deleteTrip(String id) async {
    await tripRepository.deleteTrip(id);
    await _refreshEntities();
    notifyListeners();
  }

  Future<void> saveChecklistItem(ChecklistItem item) async {
    await tripRepository.saveChecklistItem(item);
    await _refreshEntities();
    notifyListeners();
  }

  Future<void> toggleChecklistItem(ChecklistItem item) async {
    await tripRepository.saveChecklistItem(
      item.copyWith(isCompleted: !item.isCompleted),
    );
    await _refreshEntities();
    notifyListeners();
  }

  Future<void> deleteChecklistItem(String id) async {
    await tripRepository.deleteChecklistItem(id);
    await _refreshEntities();
    notifyListeners();
  }

  Future<void> clearAllLocalData() async {
    await appDatabase.clearAllData();
    await _refreshEntities();
    notifyListeners();
  }

  /// Replaces or merges validated records from an imported JSON backup.
  Future<void> importSnapshot({
    required List<Pet> pets,
    required List<HealthRecord> healthRecords,
    required List<TravelDocument> documents,
    required List<Trip> trips,
    required List<ChecklistItem> checklistItems,
    required bool replaceExisting,
  }) async {
    if (replaceExisting) {
      await appDatabase.clearAllData();
    }
    for (final pet in pets) {
      await petRepository.save(pet);
    }
    for (final record in healthRecords) {
      await healthRecordRepository.save(record);
    }
    for (final doc in documents) {
      await documentRepository.save(doc);
    }
    for (final trip in trips) {
      await tripRepository.saveTrip(trip);
    }
    for (final item in checklistItems) {
      await tripRepository.saveChecklistItem(item);
    }
    await _refreshEntities();
    notifyListeners();
  }

  /// Inserts demo records on request so new users can explore the app offline.
  Future<void> loadDemoData() async {
    final now = DateTime.now();
    const buddyId = 'demo-pet-buddy';
    const lunaId = 'demo-pet-luna';
    await savePet(
      Pet(
        id: buddyId,
        name: 'Buddy',
        species: 'Dog',
        breed: 'Golden Retriever',
        dateOfBirth: DateTime(2023, 5, 12),
        weightKg: 29.5,
        microchipId: '985112000123456',
        ownerName: 'Aarav Sharma',
        ownerPhone: '+91 98765 43210',
        notes: 'Prefers soft travel blanket and water breaks every 2 hours.',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await savePet(
      Pet(
        id: lunaId,
        name: 'Luna',
        species: 'Cat',
        breed: 'British Shorthair',
        dateOfBirth: DateTime(2024, 3, 20),
        weightKg: 4.1,
        ownerName: 'Aarav Sharma',
        notes: 'Use ventilated hard carrier during transit.',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await saveHealthRecord(
      HealthRecord(
        id: 'demo-hr-rabies',
        petId: buddyId,
        title: 'Rabies Booster Vaccination',
        category: 'Vaccination',
        recordDate: now.subtract(const Duration(days: 120)),
        expiryDate: now.add(const Duration(days: 245)),
        clinicName: 'Green Paws Clinic',
        notes: 'Annual domestic booster.',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await saveHealthRecord(
      HealthRecord(
        id: 'demo-hr-fvrcp',
        petId: lunaId,
        title: 'FVRCP Checkup',
        category: 'Vet Checkup',
        recordDate: now.subtract(const Duration(days: 350)),
        expiryDate: now.add(const Duration(days: 15)),
        clinicName: 'CareVet Hospital',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await saveDocument(
      TravelDocument(
        id: 'demo-doc-rabies',
        petId: buddyId,
        title: 'Rabies Vaccination Certificate',
        category: 'Certificate',
        issuedDate: now.subtract(const Duration(days: 120)),
        expiryDate: now.add(const Duration(days: 245)),
        notes: 'Keep printed copy handy when traveling.',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await saveDocument(
      TravelDocument(
        id: 'demo-doc-chip',
        petId: buddyId,
        title: 'Microchip Registration Summary',
        category: 'Identity',
        notes: 'ISO microchip 985112000123456',
        createdAt: now,
        updatedAt: now,
      ),
    );
    await saveTrip(
      Trip(
        id: 'demo-trip-goa',
        petId: buddyId,
        title: 'Coastal Weekend',
        destination: 'Goa',
        travelMode: 'Car',
        startDate: now.add(const Duration(days: 14)),
        endDate: now.add(const Duration(days: 17)),
        notes: 'Confirm pet-friendly homestay check-in time.',
        createdAt: now,
        updatedAt: now,
      ),
      initialItems: const [
        ChecklistItem(
          id: 'demo-c-1',
          tripId: 'demo-trip-goa',
          label: 'Pack rabies certificate copy',
          isCompleted: true,
          sortOrder: 0,
        ),
        ChecklistItem(
          id: 'demo-c-2',
          tripId: 'demo-trip-goa',
          label: 'Verify microchip collar tag',
          isCompleted: true,
          sortOrder: 1,
        ),
        ChecklistItem(
          id: 'demo-c-3',
          tripId: 'demo-trip-goa',
          label: 'Pack travel bowl and food',
          sortOrder: 2,
        ),
      ],
    );
  }
}
