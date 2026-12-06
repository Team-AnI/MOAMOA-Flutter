import 'package:freezed_annotation/freezed_annotation.dart';

part 'reject_payment_request.freezed.dart';
part 'reject_payment_request.g.dart';

@freezed
abstract class RejectPaymentRequest with _$RejectPaymentRequest {
  const factory RejectPaymentRequest({
    @JsonKey(includeToJson: false) required int meetingId,
    @JsonKey(includeToJson: false) required int settlementId,
    @JsonKey(includeToJson: false) required int paymentId,
    @JsonKey(includeIfNull: false) String? reason,
  }) = _RejectPaymentRequest;
  factory RejectPaymentRequest.fromJson(Map<String, dynamic> json) =>
      _$RejectPaymentRequestFromJson(json);
}
