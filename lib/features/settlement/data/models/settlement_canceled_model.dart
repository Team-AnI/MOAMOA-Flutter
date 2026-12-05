import 'package:freezed_annotation/freezed_annotation.dart';

import 'settlement_id_json.dart';

part 'settlement_canceled_model.freezed.dart';
part 'settlement_canceled_model.g.dart';

@freezed
abstract class SettlementCanceledModel with _$SettlementCanceledModel {
  const factory SettlementCanceledModel({
    @JsonKey(fromJson: readSettlementId) required int settlementId,
    required String status,
    required DateTime canceledAt,
    String? cancelReason,
    @JsonKey(fromJson: readOptionalSettlementId) int? noticeId,
  }) = _SettlementCanceledModel;
  factory SettlementCanceledModel.fromJson(Map<String, dynamic> json) =>
      _$SettlementCanceledModelFromJson(json);
}
