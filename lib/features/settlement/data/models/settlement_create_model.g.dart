// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_create_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SettlementCreateModel _$SettlementCreateModelFromJson(
  Map<String, dynamic> json,
) => _SettlementCreateModel(
  settlementId: readSettlementId(json['settlementId']),
  title: json['title'] as String,
  totalAmount: (json['totalAmount'] as num).toInt(),
  memberCount: (json['memberCount'] as num).toInt(),
  status: json['status'] as String,
  noticeId: readOptionalSettlementId(json['noticeId']),
);

Map<String, dynamic> _$SettlementCreateModelToJson(
  _SettlementCreateModel instance,
) => <String, dynamic>{
  'settlementId': instance.settlementId,
  'title': instance.title,
  'totalAmount': instance.totalAmount,
  'memberCount': instance.memberCount,
  'status': instance.status,
  'noticeId': instance.noticeId,
};
