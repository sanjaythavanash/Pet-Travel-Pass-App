import 'package:sqflite_common/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

DatabaseFactory createPlatformDatabaseFactory() => databaseFactoryFfiWeb;

Future<String> resolveDatabasePath(String fileName) async => fileName;
