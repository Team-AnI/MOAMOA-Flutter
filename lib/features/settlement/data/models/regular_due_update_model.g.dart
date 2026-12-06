// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'regular_due_update_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RegularDueUpdateModel _$RegularDueUpdateModelFromJson(
  Map<String, dynamic> json,
) => _RegularDueUpdateModel(
  regularDuesId: readSettlementId(json['regularDuesId']),
  title: json['title'] as String,
  amount: (json['amount'] as num).toInt(),
  cycleType: json['cycleType'] as String,
  cycleDay: json['cycleDay'] as String,
  sendTime: json['sendTime'] as String,
  dueDays: (json['dueDays'] as num).toInt(),
  bankName: json['bankName'] as String,
  accountNumber: json['accountNumber'] as String,
  accountHolder: json['accountHolder'] as String,
  isActive: json['isActive'] as bool,
  postNotice: json['postNotice'] as bool,
  currentSettlementApplied: json['currentSettlementApplied'] as bool?,
);

Map<String, dynamic> _$RegularDueUpdateModelToJson(
  _RegularDueUpdateModel instance,
) => <String, dynamic>{
  'regularDuesId': instance.regularDuesId,
  'title': instance.title,
  'amount': instance.amount,
  'cycleType': instance.cycleType,
  'cycleDay': instance.cycleDay,
  'sendTime': instance.sendTime,
  'dueDays': instance.dueDays,
  'bankName': instance.bankName,
  'accountNumber': instance.accountNumber,
  'accountHolder': instance.accountHolder,
  'isActive': instance.isActive,
  'postNotice': instance.postNotice,
  'currentSettlementApplied': instance.currentSettlementApplied,
};
