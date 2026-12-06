import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/payment_action.dart';
import '../../domain/entities/payment_status.dart';
import 'settlement_id_json.dart';

part 'payment_action_model.freezed.dart';
part 'payment_action_model.g.dart';

@freezed
abstract class PaymentActionModel with _$PaymentActionModel {
  const factory PaymentActionModel({
    @JsonKey(fromJson: readSettlementId) required int paymentId,
    required String status,
    DateTime? submittedAt,
    DateTime? confirmedAt,
    DateTime? refundedAt,
    String? rejectionReason,
  }) = _PaymentActionModel;
  factory PaymentActionModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentActionModelFromJson(json);
}

extension PaymentActionModelX on PaymentActionModel {
  PaymentAction toEntity() => PaymentAction(
    paymentId: paymentId,
    status: PaymentStatus.fromServer(status),
    submittedAt: submittedAt,
    confirmedAt: confirmedAt,
    rejectionReason: rejectionReason,
  );
}
