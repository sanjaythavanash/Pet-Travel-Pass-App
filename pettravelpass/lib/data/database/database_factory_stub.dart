import 'package:sqflite_common/sqflite.dart';

DatabaseFactory createPlatformDatabaseFactory() {
  throw UnsupportedError('No database factory available for this platform.');
}

Future<String> resolveDatabasePath(String fileName) {
  throw UnsupportedError('No database path resolver for this platform.');
}
