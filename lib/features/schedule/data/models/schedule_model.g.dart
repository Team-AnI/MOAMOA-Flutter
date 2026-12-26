// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScheduleModel _$ScheduleModelFromJson(Map<String, dynamic> json) =>
    _ScheduleModel(
      id: (json['scheduleId'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      startAt: DateTime.parse(json['startAt'] as String),
      endAt: json['endAt'] == null
          ? null
          : DateTime.parse(json['endAt'] as String),
      location: json['location'] as String? ?? '',
      preparation: json['preparation'] as String? ?? '',
      responseDeadlineAt: json['responseDeadlineAt'] == null
          ? null
          : DateTime.parse(json['responseDeadlineAt'] as String),
      status: json['status'] as String? ?? 'SCHEDULED',
    );

Map<String, dynamic> _$ScheduleModelToJson(_ScheduleModel instance) =>
    <String, dynamic>{
      'scheduleId': instance.id,
      'title': instance.title,
      'description': instance.description,
      'startAt': instance.startAt.toIso8601String(),
      'endAt': instance.endAt?.toIso8601String(),
      'location': instance.location,
      'preparation': instance.preparation,
      'responseDeadlineAt': instance.responseDeadlineAt?.toIso8601String(),
      'status': instance.status,
    };
