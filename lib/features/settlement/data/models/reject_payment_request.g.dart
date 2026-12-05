// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reject_payment_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RejectPaymentRequest _$RejectPaymentRequestFromJson(
  Map<String, dynamic> json,
) => _RejectPaymentRequest(
  meetingId: (json['meetingId'] as num).toInt(),
  settlementId: (json['settlementId'] as num).toInt(),
  paymentId: (json['paymentId'] as num).toInt(),
  reason: json['reason'] as String?,
);

Map<String, dynamic> _$RejectPaymentRequestToJson(
  _RejectPaymentRequest instance,
) => <String, dynamic>{'reason': ?instance.reason};
