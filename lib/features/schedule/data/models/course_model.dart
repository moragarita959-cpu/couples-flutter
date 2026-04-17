import '../../domain/entities/course.dart';

class CourseModel extends Course {
  const CourseModel({
    required super.id,
    required super.title,
    required super.weekday,
    required super.startMinute,
    required super.endMinute,
    required super.startWeek,
    required super.endWeek,
    required super.repeatWeekly,
    required super.startPeriod,
    required super.endPeriod,
    required super.location,
    required super.teacher,
    required super.note,
    required super.owner,
    required super.colorHex,
    required super.createdAt,
  });
}
