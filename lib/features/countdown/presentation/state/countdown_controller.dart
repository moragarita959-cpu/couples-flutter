import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/countdown_event.dart';
import '../../domain/entities/countdown_settings.dart';
import '../../domain/usecases/add_event.dart';
import '../../domain/usecases/delete_event.dart';
import '../../domain/usecases/get_countdown_settings.dart';
import '../../domain/usecases/get_events.dart';
import '../../domain/usecases/save_countdown_settings.dart';
import '../../domain/usecases/update_event.dart';
import 'countdown_state.dart';

class CountdownController extends StateNotifier<CountdownState> {
  CountdownController(
    this._addEvent,
    this._getEvents,
    this._updateEvent,
    this._deleteEvent,
    this._getSettings,
    this._saveSettings,
  ) : super(const CountdownState()) {
    load();
  }

  final AddEvent _addEvent;
  final GetEvents _getEvents;
  final UpdateEvent _updateEvent;
  final DeleteEvent _deleteEvent;
  final GetCountdownSettings _getSettings;
  final SaveCountdownSettings _saveSettings;

  static final DateTime _fallbackLoveStartDate = DateTime(2024, 1, 1);

  DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  int _daysUntil(DateTime targetDate) {
    final now = _dateOnly(DateTime.now());
    final target = _dateOnly(targetDate);
    return target.difference(now).inDays;
  }

  int _calculateLoveDays(CountdownSettings settings) {
    if (settings.loveDaysOverride != null && settings.loveDaysOverride! >= 0) {
      return settings.loveDaysOverride!;
    }
    final now = _dateOnly(DateTime.now());
    final start = _dateOnly(settings.loveStartDate ?? _fallbackLoveStartDate);
    return now.difference(start).inDays;
  }

  Future<void> load() async {
    final events = await _getEvents();
    final settings = await _getSettings();
    final sorted = List<CountdownEvent>.from(events)
      ..sort((a, b) => _daysUntil(a.date).compareTo(_daysUntil(b.date)));
    state = state.copyWith(
      events: sorted,
      settings: settings,
      loveDays: _calculateLoveDays(settings),
      errorMessage: null,
    );
  }

  Future<bool> add({
    required String name,
    required DateTime? date,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      state = state.copyWith(errorMessage: 'Name is required');
      return false;
    }
    if (date == null) {
      state = state.copyWith(errorMessage: 'Please select a date');
      return false;
    }

    await _addEvent(trimmedName, _dateOnly(date));
    await load();
    return true;
  }

  Future<bool> edit({
    required String id,
    required String name,
    required DateTime? date,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      state = state.copyWith(errorMessage: 'Name is required');
      return false;
    }
    if (date == null) {
      state = state.copyWith(errorMessage: 'Please select a date');
      return false;
    }

    await _updateEvent(id: id, name: trimmedName, date: _dateOnly(date));
    await load();
    return true;
  }

  Future<void> remove(String id) async {
    await _deleteEvent(id);
    await load();
  }

  Future<bool> saveRelationshipSettings({
    required DateTime? loveStartDate,
    required String manualLoveDaysText,
  }) async {
    final trimmed = manualLoveDaysText.trim();
    int? overrideDays;
    if (trimmed.isNotEmpty) {
      overrideDays = int.tryParse(trimmed);
      if (overrideDays == null || overrideDays < 0) {
        state = state.copyWith(
          errorMessage: 'Manual days override must be a non-negative integer',
        );
        return false;
      }
    }

    await _saveSettings(
      loveStartDate: loveStartDate == null ? null : _dateOnly(loveStartDate),
      loveDaysOverride: overrideDays,
    );
    await load();
    return true;
  }

  int getRemainingDays(DateTime date) {
    return _daysUntil(date);
  }
}
