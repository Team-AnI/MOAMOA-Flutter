import 'package:freezed_annotation/freezed_annotation.dart';

part 'submit_payment_request.freezed.dart';
part 'submit_payment_request.g.dart';

@freezed
abstract class SubmitPaymentRequest with _$SubmitPaymentRequest {
  const factory SubmitPaymentRequest({
    @JsonKey(includeToJson: false) required int meetingId,
    @JsonKey(includeToJson: false) required int settlementId,
  }) = _SubmitPaymentRequest;
  factory SubmitPaymentRequest.fromJson(Map<String, dynamic> json) =>
      _$SubmitPaymentRequestFromJson(json);
}
