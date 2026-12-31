import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

DatabaseFactory createPlatformDatabaseFactory() => databaseFactory;

Future<String> resolveDatabasePath(String fileName) async {
  final dir = await getDatabasesPath();
  return p.join(dir, fileName);
}
