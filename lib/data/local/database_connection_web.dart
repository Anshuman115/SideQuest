import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:sqlite3/wasm.dart';

QueryExecutor openDatabaseConnection(String name) {
  return LazyDatabase(() async {
    final sqlite3 = await WasmSqlite3.loadFromUrl(Uri.parse('sqlite3.wasm'));
    sqlite3.registerVirtualFileSystem(
      await IndexedDbFileSystem.open(dbName: name),
      makeDefault: true,
    );
    return WasmDatabase(sqlite3: sqlite3, path: '/database');
  });
}
