// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_update.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AttendanceUpdate _$AttendanceUpdateFromJson(Map<String, dynamic> json) =>
    _AttendanceUpdate(
      memberId: (json['memberId'] as num).toInt(),
      status: $enumDecode(_$AttendanceUpdateStatusEnumMap, json['status']),
    );

Map<String, dynamic> _$AttendanceUpdateToJson(_AttendanceUpdate instance) =>
    <String, dynamic>{
      'memberId': instance.memberId,
      'status': _$AttendanceUpdateStatusEnumMap[instance.status]!,
    };

const _$AttendanceUpdateStatusEnumMap = {
  AttendanceUpdateStatus.present: 'PRESENT',
  AttendanceUpdateStatus.late: 'LATE',
  AttendanceUpdateStatus.absent: 'ABSENT',
};
