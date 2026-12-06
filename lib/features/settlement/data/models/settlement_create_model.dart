import 'package:freezed_annotation/freezed_annotation.dart';

import 'settlement_id_json.dart';

part 'settlement_create_model.freezed.dart';
part 'settlement_create_model.g.dart';

@freezed
abstract class SettlementCreateModel with _$SettlementCreateModel {
  const factory SettlementCreateModel({
    @JsonKey(fromJson: readSettlementId) required int settlementId,
    required String title,
    required int totalAmount,
    required int memberCount,
    required String status,
    @JsonKey(fromJson: readOptionalSettlementId) int? noticeId,
  }) = _SettlementCreateModel;
  factory SettlementCreateModel.fromJson(Map<String, dynamic> json) =>
      _$SettlementCreateModelFromJson(json);
}
