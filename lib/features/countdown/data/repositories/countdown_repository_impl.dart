import '../../domain/entities/countdown_settings.dart';
import '../../domain/entities/countdown_event.dart';
import '../../domain/repositories/countdown_repository.dart';
import '../datasources/countdown_mock_data_source.dart';

class CountdownRepositoryImpl implements CountdownRepository {
  const CountdownRepositoryImpl(this._dataSource);

  final CountdownMockDataSource _dataSource;

  @override
  Future<CountdownEvent> addEvent(String name, DateTime date) {
    return _dataSource.addEvent(name, date);
  }

  @override
  Future<CountdownEvent> updateEvent(String id, String name, DateTime date) {
    return _dataSource.updateEvent(id, name, date);
  }

  @override
  Future<void> deleteEvent(String id) {
    return _dataSource.deleteEvent(id);
  }

  @override
  Future<List<CountdownEvent>> getEvents() {
    return _dataSource.getEvents();
  }

  @override
  Future<CountdownSettings> getSettings() {
    return _dataSource.getSettings();
  }

  @override
  Future<void> saveSettings({
    DateTime? loveStartDate,
    int? loveDaysOverride,
  }) {
    return _dataSource.saveSettings(
      loveStartDate: loveStartDate,
      loveDaysOverride: loveDaysOverride,
    );
  }
}
