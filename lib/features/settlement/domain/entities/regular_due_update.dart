import 'package:freezed_annotation/freezed_annotation.dart';

import 'dues_cycle.dart';

part 'regular_due_update.freezed.dart';

@freezed
abstract class RegularDueUpdate with _$RegularDueUpdate {
  /// 개발 단계의 요청 계약 검사이며 주기 미변경인 null은 허용합니다.
  @Assert('cycle != DuesCycle.unknown', '알 수 없는 회비 주기는 요청 입력에 사용할 수 없습니다.')
  const factory RegularDueUpdate({
    String? title,
    int? amount,
    DuesCycle? cycle,
    String? cycleDay,
    String? sendTime,
    int? dueDays,
    String? bankName,
    String? accountNumber,
    String? accountHolder,
    bool? isActive,
    bool? postNotice,
    @Default(false) bool applyToCurrentSettlement,
  }) = _RegularDueUpdate;
}

extension RegularDueUpdateX on RegularDueUpdate {
  /// null인 항목은 변경하지 않습니다. false와 0은 변경할 값입니다.
  bool get isEmpty =>
      title == null &&
      amount == null &&
      cycle == null &&
      cycleDay == null &&
      sendTime == null &&
      dueDays == null &&
      bankName == null &&
      accountNumber == null &&
      accountHolder == null &&
      isActive == null &&
      postNotice == null &&
      !applyToCurrentSettlement;
}
