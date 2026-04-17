import 'package:drift/drift.dart';

class BillRecordsTable extends Table {
  @override
  String get tableName => 'bill_records';

  TextColumn get id => text()();

  TextColumn get type => text()();

  RealColumn get amount => real()();

  TextColumn get category => text().withDefault(const Constant('other'))();

  TextColumn get note => text()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>>? get primaryKey => <Column<Object>>{id};
}
