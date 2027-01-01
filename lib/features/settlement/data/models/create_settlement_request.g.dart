// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_settlement_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateSettlementRequest _$CreateSettlementRequestFromJson(
  Map<String, dynamic> json,
) => _CreateSettlementRequest(
  meetingId: (json['meetingId'] as num).toInt(),
  scheduleId: (json['scheduleId'] as num?)?.toInt(),
  title: json['title'] as String,
  totalAmount: (json['totalAmount'] as num).toInt(),
  memberIds: (json['memberIds'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  bankName: json['bankName'] as String,
  accountNumber: json['accountNumber'] as String,
  accountHolder: json['accountHolder'] as String,
  dueAt: DateTime.parse(json['dueAt'] as String),
  postNotice: json['postNotice'] as bool? ?? false,
  replacesSettlementId: (json['replacesSettlementId'] as num?)?.toInt(),
);

Map<String, dynamic> _$CreateSettlementRequestToJson(
  _CreateSettlementRequest instance,
) => <String, dynamic>{
  'scheduleId': ?instance.scheduleId,
  'title': instance.title,
  'totalAmount': instance.totalAmount,
  'memberIds': instance.memberIds,
  'bankName': instance.bankName,
  'accountNumber': instance.accountNumber,
  'accountHolder': instance.accountHolder,
  'dueAt': utcIsoString(instance.dueAt),
  'postNotice': instance.postNotice,
  'replacesSettlementId': ?instance.replacesSettlementId,
};
