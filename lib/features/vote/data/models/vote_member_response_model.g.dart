// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vote_member_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VoteMemberResponseModel _$VoteMemberResponseModelFromJson(
  Map<String, dynamic> json,
) => _VoteMemberResponseModel(
  memberId: (json['memberId'] as num).toInt(),
  userName: _readUserName(json, 'userName') as String?,
  profileColor: json['profileColor'] as String?,
  responded: json['responded'] as bool,
  submittedAt: json['submittedAt'] == null
      ? null
      : DateTime.parse(json['submittedAt'] as String),
);

Map<String, dynamic> _$VoteMemberResponseModelToJson(
  _VoteMemberResponseModel instance,
) => <String, dynamic>{
  'memberId': instance.memberId,
  'userName': instance.userName,
  'profileColor': instance.profileColor,
  'responded': instance.responded,
  'submittedAt': instance.submittedAt?.toIso8601String(),
};
