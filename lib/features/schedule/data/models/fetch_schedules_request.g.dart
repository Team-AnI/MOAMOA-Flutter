// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fetch_schedules_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FetchSchedulesRequest _$FetchSchedulesRequestFromJson(
  Map<String, dynamic> json,
) => _FetchSchedulesRequest(
  meetingId: (json['meetingId'] as num).toInt(),
  from: DateTime.parse(json['from'] as String),
  to: DateTime.parse(json['to'] as String),
);

Map<String, dynamic> _$FetchSchedulesRequestToJson(
  _FetchSchedulesRequest instance,
) => <String, dynamic>{
  'from': _dateString(instance.from),
  'to': _dateString(instance.to),
};
