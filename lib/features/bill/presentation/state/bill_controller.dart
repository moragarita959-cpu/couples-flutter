import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/bill_record.dart';
import '../../domain/usecases/create_bill_record.dart';
import '../../domain/usecases/get_bill_records.dart';
import '../../domain/usecases/get_bill_summary.dart';
import 'bill_state.dart';

class BillController extends StateNotifier<BillState> {
  BillController(
    this._createBillRecord,
    this._getBillRecords,
    this._getBillSummary,
  ) : super(const BillState()) {
    load();
  }

  final CreateBillRecord _createBillRecord;
  final GetBillRecords _getBillRecords;
  final GetBillSummary _getBillSummary;

  Future<void> load() async {
    final records = await _getBillRecords();
    final summary = await _getBillSummary();
    state = state.copyWith(
      records: records,
      summary: summary,
      errorMessage: null,
    );
  }

  Future<bool> create({
    required BillType type,
    required BillCategory category,
    required String amountText,
    required String note,
  }) async {
    final raw = amountText.trim();
    if (raw.isEmpty) {
      state = state.copyWith(errorMessage: 'Amount is required');
      return false;
    }

    final amount = double.tryParse(raw);
    if (amount == null || amount <= 0) {
      state = state.copyWith(errorMessage: 'Amount must be greater than 0');
      return false;
    }

    try {
      await _createBillRecord(type, category, amount, note);
      final records = await _getBillRecords();
      final summary = await _getBillSummary();
      state = state.copyWith(
        records: records,
        summary: summary,
        errorMessage: null,
      );
      return true;
    } catch (_) {
      state = state.copyWith(errorMessage: 'Failed to save bill record');
      return false;
    }
  }
}
