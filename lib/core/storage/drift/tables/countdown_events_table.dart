import 'package:drift/drift.dart';

class CountdownEventsTable extends Table {
  @override
  String get tableName => 'countdown_events';

  TextColumn get id => text()();

  TextColumn get name => text()();

  DateTimeColumn get date => dateTime()();

  @override
  Set<Column<Object>>? get primaryKey => <Column<Object>>{id};
}
