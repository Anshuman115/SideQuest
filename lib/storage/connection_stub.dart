import 'package:drift/drift.dart';

QueryExecutor openDatabaseConnection(String name) {
  throw UnsupportedError('No database backend for this platform: $name');
}
