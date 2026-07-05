import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<Database> initNativeDatabase(String filePath, Future<void> Function(Database db, int version) onCreateCallback) async {
  sqfliteFfiInit();
  final databaseFactory = databaseFactoryFfi;
  final dbPath = await getApplicationSupportDirectory();
  final path = join(dbPath.path, filePath);

  return await databaseFactory.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: onCreateCallback,
    ),
  );
}
