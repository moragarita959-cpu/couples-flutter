import '../entities/bill_record.dart';

abstract class BillRepository {
  Future<BillRecord> createRecord(
    BillType type,
    BillCategory category,
    double amount,
    String note,
  );

  Future<List<BillRecord>> getRecords();

  Future<BillSummary> getSummary();
}
