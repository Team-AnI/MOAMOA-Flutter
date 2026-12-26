// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_member_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AttendanceMemberModel _$AttendanceMemberModelFromJson(
  Map<String, dynamic> json,
) => _AttendanceMemberModel(
  memberId: (json['memberId'] as num).toInt(),
  userName: json['userName'] as String?,
  profileColor: json['profileColor'] as String?,
  status: json['status'] as String,
);

Map<String, dynamic> _$AttendanceMemberModelToJson(
  _AttendanceMemberModel instance,
) => <String, dynamic>{
  'memberId': instance.memberId,
  'userName': instance.userName,
  'profileColor': instance.profileColor,
  'status': instance.status,
};
