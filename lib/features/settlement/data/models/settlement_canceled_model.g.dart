// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_canceled_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SettlementCanceledModel _$SettlementCanceledModelFromJson(
  Map<String, dynamic> json,
) => _SettlementCanceledModel(
  settlementId: readSettlementId(json['settlementId']),
  status: json['status'] as String,
  canceledAt: DateTime.parse(json['canceledAt'] as String),
  cancelReason: json['cancelReason'] as String?,
  noticeId: readOptionalSettlementId(json['noticeId']),
);

Map<String, dynamic> _$SettlementCanceledModelToJson(
  _SettlementCanceledModel instance,
) => <String, dynamic>{
  'settlementId': instance.settlementId,
  'status': instance.status,
  'canceledAt': instance.canceledAt.toIso8601String(),
  'cancelReason': instance.cancelReason,
  'noticeId': instance.noticeId,
};
