import '../../domain/entities/bill_record.dart';

class BillState {
  const BillState({
    this.records = const <BillRecord>[],
    this.summary = const BillSummary.empty(),
    this.errorMessage,
  });

  final List<BillRecord> records;
  final BillSummary summary;
  final String? errorMessage;

  BillState copyWith({
    List<BillRecord>? records,
    BillSummary? summary,
    String? errorMessage,
  }) {
    return BillState(
      records: records ?? this.records,
      summary: summary ?? this.summary,
      errorMessage: errorMessage,
    );
  }
}
