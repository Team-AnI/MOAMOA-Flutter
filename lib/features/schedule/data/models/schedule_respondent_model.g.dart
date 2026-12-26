// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule_respondent_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScheduleRespondentModel _$ScheduleRespondentModelFromJson(
  Map<String, dynamic> json,
) => _ScheduleRespondentModel(
  memberId: (json['memberId'] as num).toInt(),
  userName: json['userName'] as String?,
  profileColor: json['profileColor'] as String?,
  respondedAt: json['respondedAt'] == null
      ? null
      : DateTime.parse(json['respondedAt'] as String),
);

Map<String, dynamic> _$ScheduleRespondentModelToJson(
  _ScheduleRespondentModel instance,
) => <String, dynamic>{
  'memberId': instance.memberId,
  'userName': instance.userName,
  'profileColor': instance.profileColor,
  'respondedAt': instance.respondedAt?.toIso8601String(),
};
