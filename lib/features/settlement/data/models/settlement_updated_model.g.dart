// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_updated_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SettlementUpdatedModel _$SettlementUpdatedModelFromJson(
  Map<String, dynamic> json,
) => _SettlementUpdatedModel(
  settlementId: readSettlementId(json['settlementId']),
  title: json['title'] as String,
  scheduleId: readOptionalSettlementId(json['scheduleId']),
  totalAmount: (json['totalAmount'] as num).toInt(),
  memberCount: (json['memberCount'] as num).toInt(),
  bankName: json['bankName'] as String,
  accountNumber: json['accountNumber'] as String,
  accountHolder: json['accountHolder'] as String,
  dueAt: DateTime.parse(json['dueAt'] as String),
  status: json['status'] as String,
  noticeId: readOptionalSettlementId(json['noticeId']),
);

Map<String, dynamic> _$SettlementUpdatedModelToJson(
  _SettlementUpdatedModel instance,
) => <String, dynamic>{
  'settlementId': instance.settlementId,
  'title': instance.title,
  'scheduleId': instance.scheduleId,
  'totalAmount': instance.totalAmount,
  'memberCount': instance.memberCount,
  'bankName': instance.bankName,
  'accountNumber': instance.accountNumber,
  'accountHolder': instance.accountHolder,
  'dueAt': instance.dueAt.toIso8601String(),
  'status': instance.status,
  'noticeId': instance.noticeId,
};
