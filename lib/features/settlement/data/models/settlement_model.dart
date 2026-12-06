import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/payment_status.dart';
import '../../domain/entities/settlement.dart';
import '../../domain/entities/settlement_status.dart';
import 'settlement_id_json.dart';

part 'settlement_model.freezed.dart';
part 'settlement_model.g.dart';

@freezed
abstract class SettlementModel with _$SettlementModel {
  const factory SettlementModel({
    @JsonKey(fromJson: readSettlementId) required int settlementId,
    required String title,
    @JsonKey(fromJson: readOptionalSettlementId) int? scheduleId,
    required int totalAmount,
    required int memberCount,
    required DateTime dueAt,
    required DateTime createdAt,
    required String status,
    DateTime? canceledAt,
    int? myAmount,
    String? myPaymentStatus,
    DateTime? myConfirmedAt,
  }) = _SettlementModel;
  factory SettlementModel.fromJson(Map<String, dynamic> json) =>
      _$SettlementModelFromJson(json);
}

extension SettlementModelX on SettlementModel {
  Settlement toEntity() => Settlement(
    id: settlementId,
    title: title,
    scheduleId: scheduleId,
    totalAmount: totalAmount,
    memberCount: memberCount,
    dueAt: dueAt,
    createdAt: createdAt,
    status: SettlementStatus.fromServer(status),
    canceledAt: canceledAt,
    myAmount: myAmount,
    myPaymentStatus: myPaymentStatus == null
        ? null
        : PaymentStatus.fromServer(myPaymentStatus),
    myConfirmedAt: myConfirmedAt,
  );
}
