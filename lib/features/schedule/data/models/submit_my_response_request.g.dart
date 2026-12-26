// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submit_my_response_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SubmitMyResponseRequest _$SubmitMyResponseRequestFromJson(
  Map<String, dynamic> json,
) => _SubmitMyResponseRequest(
  meetingId: (json['meetingId'] as num).toInt(),
  scheduleId: (json['scheduleId'] as num).toInt(),
  status: $enumDecode(_$ScheduleResponseStatusEnumMap, json['status']),
);

Map<String, dynamic> _$SubmitMyResponseRequestToJson(
  _SubmitMyResponseRequest instance,
) => <String, dynamic>{
  'status': _$ScheduleResponseStatusEnumMap[instance.status]!,
};

const _$ScheduleResponseStatusEnumMap = {
  ScheduleResponseStatus.attending: 'ATTENDING',
  ScheduleResponseStatus.notAttending: 'NOT_ATTENDING',
  ScheduleResponseStatus.undecided: 'UNDECIDED',
};
