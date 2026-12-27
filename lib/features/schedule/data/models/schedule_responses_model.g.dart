// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_responses_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScheduleResponsesModel _$ScheduleResponsesModelFromJson(
  Map<String, dynamic> json,
) => _ScheduleResponsesModel(
  responseDeadlineAt: json['responseDeadlineAt'] == null
      ? null
      : DateTime.parse(json['responseDeadlineAt'] as String),
  myStatus: json['myStatus'] as String?,
  summary: ScheduleResponseSummaryModel.fromJson(
    json['summary'] as Map<String, dynamic>,
  ),
  attendingMembers: (json['attendingMembers'] as List<dynamic>)
      .map((e) => ScheduleRespondentModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  notAttendingMembers: (json['notAttendingMembers'] as List<dynamic>)
      .map((e) => ScheduleRespondentModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  undecidedMembers: (json['undecidedMembers'] as List<dynamic>)
      .map((e) => ScheduleRespondentModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  noResponseMembers: (json['noResponseMembers'] as List<dynamic>)
      .map((e) => ScheduleRespondentModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ScheduleResponsesModelToJson(
  _ScheduleResponsesModel instance,
) => <String, dynamic>{
  'responseDeadlineAt': instance.responseDeadlineAt?.toIso8601String(),
  'myStatus': instance.myStatus,
  'summary': instance.summary,
  'attendingMembers': instance.attendingMembers,
  'notAttendingMembers': instance.notAttendingMembers,
  'undecidedMembers': instance.undecidedMembers,
  'noResponseMembers': instance.noResponseMembers,
};
