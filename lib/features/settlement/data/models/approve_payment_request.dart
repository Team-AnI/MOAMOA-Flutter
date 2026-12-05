import 'package:freezed_annotation/freezed_annotation.dart';

part 'approve_payment_request.freezed.dart';
part 'approve_payment_request.g.dart';

@freezed
abstract class ApprovePaymentRequest with _$ApprovePaymentRequest {
  const factory ApprovePaymentRequest({
    @JsonKey(includeToJson: false) required int meetingId,
    @JsonKey(includeToJson: false) required int settlementId,
    @JsonKey(includeToJson: false) required int paymentId,
  }) = _ApprovePaymentRequest;
  factory ApprovePaymentRequest.fromJson(Map<String, dynamic> json) =>
      _$ApprovePaymentRequestFromJson(json);
}
