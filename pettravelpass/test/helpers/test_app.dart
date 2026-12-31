import 'package:material_ui/material_ui.dart';
import 'package:pettravelpass/core/state/app_controller.dart';
import 'package:pettravelpass/data/database/app_database.dart';
import 'package:pettravelpass/data/repositories/health_record_repository.dart';
import 'package:pettravelpass/data/repositories/pet_repository.dart';
import 'package:pettravelpass/data/repositories/preferences_repository.dart';
import 'package:pettravelpass/data/repositories/travel_document_repository.dart';
import 'package:pettravelpass/data/repositories/trip_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<AppController> createTestController({bool seedDemo = false}) async {
  sqfliteFfiInit();
  SharedPreferences.setMockInitialValues({});
  final db = await AppDatabase.openCustom(factory: databaseFactoryFfi);
  final controller = AppController(
    appDatabase: db,
    petRepository: PetRepository(db),
    healthRecordRepository: HealthRecordRepository(db),
    documentRepository: TravelDocumentRepository(db),
    tripRepository: TripRepository(db),
    preferencesRepository: PreferencesRepository(),
  );
  await controller.loadAll();
  if (seedDemo) {
    await controller.loadDemoData();
  }
  return controller;
}

Widget wrapWithScope(AppController controller, Widget child) {
  return ListenableBuilder(
    listenable: controller,
    builder: (context, _) => child,
  );
}
