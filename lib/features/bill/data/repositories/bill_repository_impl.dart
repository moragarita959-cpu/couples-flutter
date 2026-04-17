import '../../domain/entities/bill_record.dart';
import '../../domain/repositories/bill_repository.dart';
import '../datasources/bill_mock_data_source.dart';

class BillRepositoryImpl implements BillRepository {
  const BillRepositoryImpl(this._dataSource);

  final BillMockDataSource _dataSource;

  @override
  Future<BillRecord> createRecord(
    BillType type,
    BillCategory category,
    double amount,
    String note,
  ) {
    return _dataSource.createRecord(type, category, amount, note);
  }

  @override
  Future<List<BillRecord>> getRecords() {
    return _dataSource.getRecords();
  }

  @override
  Future<BillSummary> getSummary() {
    return _dataSource.getSummary();
  }
}
