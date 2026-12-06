import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/settlement_detail.dart';
import '../../domain/entities/settlement_status.dart';
import '../../domain/entities/settlement_type.dart';
import 'settlement_id_json.dart';
import 'settlement_payment_model.dart';
import 'settlement_summary_model.dart';

part 'settlement_detail_model.freezed.dart';
part 'settlement_detail_model.g.dart';

@freezed
abstract class SettlementDetailModel with _$SettlementDetailModel {
  const factory SettlementDetailModel({
    @JsonKey(fromJson: readSettlementId) required int settlementId,
    required String title,
    @JsonKey(fromJson: readOptionalSettlementId) int? scheduleId,
    String? scheduleTitle,
    DateTime? scheduleStartAt,
    required int totalAmount,
    required String bankName,
    required String accountNumber,
    required String accountHolder,
    required DateTime dueAt,
    required String status,
    String? settlementType,
    @JsonKey(fromJson: readOptionalSettlementId) int? noticeId,
    DateTime? canceledAt,
    String? cancelReason,
    @JsonKey(fromJson: readOptionalSettlementId) int? replacesSettlementId,
    @JsonKey(fromJson: readOptionalSettlementId) int? replacedBySettlementId,
    SettlementPaymentModel? myPayment,
    required SettlementSummaryModel summary,
    @Default(<SettlementPaymentModel>[]) List<SettlementPaymentModel> payments,
  }) = _SettlementDetailModel;
  factory SettlementDetailModel.fromJson(Map<String, dynamic> json) =>
      _$SettlementDetailModelFromJson(json);
}

extension SettlementDetailModelX on SettlementDetailModel {
  SettlementDetail toEntity() => SettlementDetail(
    id: settlementId,
    title: title,
    scheduleId: scheduleId,
    scheduleTitle: scheduleTitle,
    scheduleStartAt: scheduleStartAt,
    totalAmount: totalAmount,
    bankName: bankName,
    accountNumber: accountNumber,
    accountHolder: accountHolder,
    dueAt: dueAt,
    status: SettlementStatus.fromServer(status),
    settlementType: SettlementType.fromServer(settlementType),
    noticeId: noticeId,
    canceledAt: canceledAt,
    cancelReason: cancelReason,
    replacesSettlementId: replacesSettlementId,
    replacedBySettlementId: replacedBySettlementId,
    myPayment: myPayment?.toEntity(),
    summary: summary.toEntity(),
    payments: payments
        .map((payment) => payment.toEntity())
        .toList(growable: false),
  );
}
