import 'package:freezed_annotation/freezed_annotation.dart';

part 'created_regular_due.freezed.dart';

/// 등록한 설정의 식별자와 이번 회차의 즉시 청구 여부입니다.
@freezed
abstract class CreatedRegularDue with _$CreatedRegularDue {
  const factory CreatedRegularDue({
    required int id,
    required bool currentPeriodBilled,
  }) = _CreatedRegularDue;
}
