import 'package:freezed_annotation/freezed_annotation.dart';

import 'dues_cycle.dart';

part 'regular_due_input.freezed.dart';

@freezed
abstract class RegularDueInput with _$RegularDueInput {
  /// 개발 단계의 요청 계약 검사이며 릴리스 입력 검증을 대신하지 않습니다.
  @Assert('cycle != DuesCycle.unknown', '알 수 없는 회비 주기는 요청 입력에 사용할 수 없습니다.')
  const factory RegularDueInput({
    required String title,
    required int amount,
    required DuesCycle cycle,
    required String cycleDay,
    required String sendTime,
    required int dueDays,
    required String bankName,
    required String accountNumber,
    required String accountHolder,
    required bool postNotice,
    @Default(false) bool billCurrentPeriod,
  }) = _RegularDueInput;
}
