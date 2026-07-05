import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Database> initNativeDatabase(String filePath, Future<void> Function(Database db, int version) onCreateCallback) async {
  throw UnsupportedError("Native database not supported on web target.");
}
