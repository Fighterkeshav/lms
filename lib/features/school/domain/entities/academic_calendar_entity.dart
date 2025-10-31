import 'package:equatable/equatable.dart';

enum EventType {
  holiday,
  exam,
  parentMeeting,
  schoolEvent,
  sportDay,
  culturalEvent,
  other,
}

class AcademicCalendarEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final DateTime startDate;
  final DateTime endDate;
  final EventType eventType;
  final bool isHoliday;
  final List<String> classIds; // Empty means all classes
  final String? location;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AcademicCalendarEntity({
    required this.id,
    required this.title,
    this.description,
    required this.startDate,
    required this.endDate,
    required this.eventType,
    required this.isHoliday,
    required this.classIds,
    this.location,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isMultiDay =>
      endDate.difference(startDate).inDays > 0;

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        startDate,
        endDate,
        eventType,
        isHoliday,
        classIds,
        location,
        createdBy,
        createdAt,
        updatedAt,
      ];
}
