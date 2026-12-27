// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'created_settlement_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreatedSettlementModel _$CreatedSettlementModelFromJson(
  Map<String, dynamic> json,
) => _CreatedSettlementModel(
  settlementId: (json['settlementId'] as num).toInt(),
  title: json['title'] as String,
  totalAmount: (json['totalAmount'] as num).toInt(),
  memberCount: (json['memberCount'] as num).toInt(),
  status: json['status'] as String,
  noticeId: (json['noticeId'] as num?)?.toInt(),
);

Map<String, dynamic> _$CreatedSettlementModelToJson(
  _CreatedSettlementModel instance,
) => <String, dynamic>{
  'settlementId': instance.settlementId,
  'title': instance.title,
  'totalAmount': instance.totalAmount,
  'memberCount': instance.memberCount,
  'status': instance.status,
  'noticeId': instance.noticeId,
};
