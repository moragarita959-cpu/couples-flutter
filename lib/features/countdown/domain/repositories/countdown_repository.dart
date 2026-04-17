import '../entities/countdown_settings.dart';
import '../entities/countdown_event.dart';

abstract class CountdownRepository {
  Future<CountdownEvent> addEvent(String name, DateTime date);

  Future<CountdownEvent> updateEvent(String id, String name, DateTime date);

  Future<void> deleteEvent(String id);

  Future<List<CountdownEvent>> getEvents();

  Future<CountdownSettings> getSettings();

  Future<void> saveSettings({
    DateTime? loveStartDate,
    int? loveDaysOverride,
  });
}
