import 'package:freezed_annotation/freezed_annotation.dart';

part 'settlement_edit_input.freezed.dart';

@freezed
abstract class SettlementEditInput with _$SettlementEditInput {
  /// null인 항목은 유지하고, unlinkSchedule이 true이면 일정 연결만 해제합니다.
  const factory SettlementEditInput({
    String? title,
    int? totalAmount,
    List<int>? memberIds,
    String? bankName,
    String? accountNumber,
    String? accountHolder,
    DateTime? dueAt,
    @Default(false) bool unlinkSchedule,
  }) = _SettlementEditInput;
}
