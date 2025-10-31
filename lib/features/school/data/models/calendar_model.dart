import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'calendar_model.freezed.dart';
part 'calendar_model.g.dart';

@freezed
class CalendarModel with _$CalendarModel {
  const factory CalendarModel({
    required String id,
    required String title,
    String? description,
    required DateTime startDate,
    required DateTime endDate,
    required String eventType,
    required bool isHoliday,
    required List<String> classIds,
    String? location,
    required String createdBy,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CalendarModel;

  factory CalendarModel.fromJson(Map<String, dynamic> json) => _$CalendarModelFromJson(json);

  factory CalendarModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CalendarModel(
      id: doc.id,
      title: data['title'],
      description: data['description'],
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      eventType: data['eventType'],
      isHoliday: data['isHoliday'],
      classIds: List<String>.from(data['classIds'] ?? []),
      location: data['location'],
      createdBy: data['createdBy'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'title': title,
    'description': description,
    'startDate': startDate,
    'endDate': endDate,
    'eventType': eventType,
    'isHoliday': isHoliday,
    'classIds': classIds,
    'location': location,
    'createdBy': createdBy,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}
