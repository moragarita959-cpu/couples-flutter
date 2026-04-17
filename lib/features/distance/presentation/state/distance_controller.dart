import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/usecases/disable_distance.dart';
import '../../domain/usecases/enable_distance.dart';
import '../../domain/usecases/get_distance_info.dart';
import '../../domain/usecases/update_distance_text.dart';
import 'distance_state.dart';

class DistanceController extends StateNotifier<DistanceState> {
  DistanceController(
    this._getDistanceInfo,
    this._enableDistance,
    this._disableDistance,
    this._updateDistanceText,
  ) : super(const DistanceState()) {
    load();
  }

  final GetDistanceInfo _getDistanceInfo;
  final EnableDistance _enableDistance;
  final DisableDistance _disableDistance;
  final UpdateDistanceText _updateDistanceText;

  Future<void> load() async {
    final info = await _getDistanceInfo();
    state = state.copyWith(
      isEnabled: info.isEnabled,
      distanceText: info.distanceText ?? 'Distance sharing is off',
      errorMessage: null,
    );
  }

  Future<void> toggle() async {
    try {
      final info = state.isEnabled
          ? await _disableDistance()
          : await _enableDistance();
      state = state.copyWith(
        isEnabled: info.isEnabled,
        distanceText: info.distanceText ?? 'Distance sharing is off',
        errorMessage: null,
      );
    } catch (_) {
      state = state.copyWith(errorMessage: 'Failed to update distance status');
    }
  }

  Future<void> saveDistanceText(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      state = state.copyWith(errorMessage: 'Distance text cannot be empty');
      return;
    }

    try {
      final info = await _updateDistanceText(trimmed);
      state = state.copyWith(
        isEnabled: info.isEnabled,
        distanceText: info.distanceText ?? trimmed,
        errorMessage: null,
      );
    } catch (_) {
      state = state.copyWith(errorMessage: 'Failed to save distance text');
    }
  }
}
