import 'package:freezed_annotation/freezed_annotation.dart';

import 'settlement_id_json.dart';

part 'regular_due_update_model.freezed.dart';
part 'regular_due_update_model.g.dart';

@freezed
abstract class RegularDueUpdateModel with _$RegularDueUpdateModel {
  const factory RegularDueUpdateModel({
    @JsonKey(fromJson: readSettlementId) required int regularDuesId,
    required String title,
    required int amount,
    required String cycleType,
    required String cycleDay,
    required String sendTime,
    required int dueDays,
    required String bankName,
    required String accountNumber,
    required String accountHolder,
    required bool isActive,
    required bool postNotice,
    bool? currentSettlementApplied,
  }) = _RegularDueUpdateModel;
  factory RegularDueUpdateModel.fromJson(Map<String, dynamic> json) =>
      _$RegularDueUpdateModelFromJson(json);
}
