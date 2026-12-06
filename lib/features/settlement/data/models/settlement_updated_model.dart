import 'package:freezed_annotation/freezed_annotation.dart';

import 'settlement_id_json.dart';

part 'settlement_updated_model.freezed.dart';
part 'settlement_updated_model.g.dart';

@freezed
abstract class SettlementUpdatedModel with _$SettlementUpdatedModel {
  const factory SettlementUpdatedModel({
    @JsonKey(fromJson: readSettlementId) required int settlementId,
    required String title,
    @JsonKey(fromJson: readOptionalSettlementId) int? scheduleId,
    required int totalAmount,
    required int memberCount,
    required String bankName,
    required String accountNumber,
    required String accountHolder,
    required DateTime dueAt,
    required String status,
    @JsonKey(fromJson: readOptionalSettlementId) int? noticeId,
  }) = _SettlementUpdatedModel;
  factory SettlementUpdatedModel.fromJson(Map<String, dynamic> json) =>
      _$SettlementUpdatedModelFromJson(json);
}
