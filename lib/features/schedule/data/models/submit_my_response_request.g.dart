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
  status: json['status'] as String,
);

Map<String, dynamic> _$SubmitMyResponseRequestToJson(
  _SubmitMyResponseRequest instance,
) => <String, dynamic>{'status': instance.status};
