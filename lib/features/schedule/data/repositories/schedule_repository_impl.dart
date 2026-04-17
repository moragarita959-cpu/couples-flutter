import '../../domain/entities/course.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../datasources/schedule_mock_data_source.dart';

class ScheduleRepositoryImpl implements ScheduleRepository {
  const ScheduleRepositoryImpl(this._dataSource);

  final ScheduleMockDataSource _dataSource;

  @override
  Future<List<Course>> getCourses() {
    return _dataSource.getCourses();
  }

  @override
  Future<Course> addCourse({
    required String title,
    required int weekday,
    required int startMinute,
    required int endMinute,
    required int startWeek,
    required int endWeek,
    required bool repeatWeekly,
    required int startPeriod,
    required int endPeriod,
    required String location,
    required String teacher,
    required String note,
    required CourseOwner owner,
    required String colorHex,
  }) {
    return _dataSource.addCourse(
      title: title,
      weekday: weekday,
      startMinute: startMinute,
      endMinute: endMinute,
      startWeek: startWeek,
      endWeek: endWeek,
      repeatWeekly: repeatWeekly,
      startPeriod: startPeriod,
      endPeriod: endPeriod,
      location: location,
      teacher: teacher,
      note: note,
      owner: owner,
      colorHex: colorHex,
    );
  }

  @override
  Future<Course> updateCourse({
    required String id,
    required String title,
    required int weekday,
    required int startMinute,
    required int endMinute,
    required int startWeek,
    required int endWeek,
    required bool repeatWeekly,
    required int startPeriod,
    required int endPeriod,
    required String location,
    required String teacher,
    required String note,
    required CourseOwner owner,
    required String colorHex,
  }) {
    return _dataSource.updateCourse(
      id: id,
      title: title,
      weekday: weekday,
      startMinute: startMinute,
      endMinute: endMinute,
      startWeek: startWeek,
      endWeek: endWeek,
      repeatWeekly: repeatWeekly,
      startPeriod: startPeriod,
      endPeriod: endPeriod,
      location: location,
      teacher: teacher,
      note: note,
      owner: owner,
      colorHex: colorHex,
    );
  }

  @override
  Future<void> deleteCourse(String id) {
    return _dataSource.deleteCourse(id);
  }
}
