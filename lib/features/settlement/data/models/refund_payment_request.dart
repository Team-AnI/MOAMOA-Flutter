import 'package:freezed_annotation/freezed_annotation.dart';

part 'refund_payment_request.freezed.dart';
part 'refund_payment_request.g.dart';

@freezed
abstract class RefundPaymentRequest with _$RefundPaymentRequest {
  const factory RefundPaymentRequest({
    @JsonKey(includeToJson: false) required int meetingId,
    @JsonKey(includeToJson: false) required int settlementId,
    @JsonKey(includeToJson: false) required int paymentId,
  }) = _RefundPaymentRequest;
  factory RefundPaymentRequest.fromJson(Map<String, dynamic> json) =>
      _$RefundPaymentRequestFromJson(json);
}
