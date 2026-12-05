import 'package:freezed_annotation/freezed_annotation.dart';

import 'settlement_id_json.dart';

part 'regular_due_create_model.freezed.dart';
part 'regular_due_create_model.g.dart';

@freezed
abstract class RegularDueCreateModel with _$RegularDueCreateModel {
  const factory RegularDueCreateModel({
    @JsonKey(fromJson: readSettlementId) required int regularDuesId,
    required String title,
    required bool isActive,
    required bool currentPeriodBilled,
  }) = _RegularDueCreateModel;
  factory RegularDueCreateModel.fromJson(Map<String, dynamic> json) =>
      _$RegularDueCreateModelFromJson(json);
}
