// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_schedule_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateScheduleRequest _$CreateScheduleRequestFromJson(
  Map<String, dynamic> json,
) => _CreateScheduleRequest(
  meetingId: (json['meetingId'] as num).toInt(),
  title: json['title'] as String,
  description: json['description'] as String?,
  startAt: DateTime.parse(json['startAt'] as String),
  endAt: json['endAt'] == null ? null : DateTime.parse(json['endAt'] as String),
  location: json['location'] as String?,
  preparation: json['preparation'] as String?,
  responseDeadlineAt: json['responseDeadlineAt'] == null
      ? null
      : DateTime.parse(json['responseDeadlineAt'] as String),
);

Map<String, dynamic> _$CreateScheduleRequestToJson(
  _CreateScheduleRequest instance,
) => <String, dynamic>{
  'title': instance.title,
  'description': ?instance.description,
  'startAt': utcIsoString(instance.startAt),
  'endAt': ?utcIsoStringOrNull(instance.endAt),
  'location': ?instance.location,
  'preparation': ?instance.preparation,
  'responseDeadlineAt': ?utcIsoStringOrNull(instance.responseDeadlineAt),
};
