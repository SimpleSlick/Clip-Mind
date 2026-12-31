import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'schema.dart';

class AppDatabase {
  AppDatabase._();
  static final instance = AppDatabase._();

  Database? _db;
  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    sqfliteFfiInit();
    final dir = await getApplicationSupportDirectory();
    final path = p.join(dir.path, 'clipmind.db');
    print('DB path: $path');

    return databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) async {
          // fk is by default off in sql lite
          await db.execute('PRAGMA foreign_keys = ON');
        },

        onCreate: (db, version) async {
          final batch = db.batch();
          for(final sql in scehma){
            batch.execute(sql);
          }
          await batch.commit(noResult: true);
          print('DB created, tables ready');
        }
      )
    );
  }
}