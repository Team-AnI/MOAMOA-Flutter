// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_response_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScheduleResponseSummaryModel _$ScheduleResponseSummaryModelFromJson(
  Map<String, dynamic> json,
) => _ScheduleResponseSummaryModel(
  attendingCount: (json['attendingCount'] as num).toInt(),
  notAttendingCount: (json['notAttendingCount'] as num).toInt(),
  undecidedCount: (json['undecidedCount'] as num).toInt(),
  noResponseCount: (json['noResponseCount'] as num).toInt(),
  totalCount: (json['totalCount'] as num).toInt(),
);

Map<String, dynamic> _$ScheduleResponseSummaryModelToJson(
  _ScheduleResponseSummaryModel instance,
) => <String, dynamic>{
  'attendingCount': instance.attendingCount,
  'notAttendingCount': instance.notAttendingCount,
  'undecidedCount': instance.undecidedCount,
  'noResponseCount': instance.noResponseCount,
  'totalCount': instance.totalCount,
};
