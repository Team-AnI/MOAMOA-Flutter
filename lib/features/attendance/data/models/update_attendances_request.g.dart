// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_attendances_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateAttendancesRequest _$UpdateAttendancesRequestFromJson(
  Map<String, dynamic> json,
) => _UpdateAttendancesRequest(
  meetingId: (json['meetingId'] as num).toInt(),
  scheduleId: (json['scheduleId'] as num).toInt(),
  attendances: (json['attendances'] as List<dynamic>)
      .map((e) => AttendanceUpdate.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$UpdateAttendancesRequestToJson(
  _UpdateAttendancesRequest instance,
) => <String, dynamic>{'attendances': _attendancesToJson(instance.attendances)};
