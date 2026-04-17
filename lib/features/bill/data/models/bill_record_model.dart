import '../../domain/entities/bill_record.dart';

class BillRecordModel extends BillRecord {
  const BillRecordModel({
    required super.id,
    required super.type,
    required super.category,
    required super.amount,
    required super.note,
    required super.createdAt,
  });
}
