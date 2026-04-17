import 'package:drift/drift.dart';

class TodosTable extends Table {
  @override
  String get tableName => 'todos';

  TextColumn get id => text()();

  TextColumn get title => text()();

  TextColumn get description => text()();

  DateTimeColumn get dueAt => dateTime().nullable()();

  TextColumn get owner => text()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>>? get primaryKey => <Column<Object>>{id};
}
