import 'package:freezed_annotation/freezed_annotation.dart';

part 'schedule_exception.freezed.dart';

/// 일정 요청이 실패했을 때 Repository 가 던지는 예외입니다.
///
/// Repository 구현체가 서버 오류(통신규약 error.code / error.message)와 통신 실패를 이 예외로 바꿉니다.
/// 화면은 [message] 만 보여줍니다.
@freezed
abstract class ScheduleException with _$ScheduleException implements Exception {
  const factory ScheduleException({
    /// 사용자에게 보여줄 안내 문구
    required String message,

    /// 서버 오류 코드 (예: VALIDATION_ERROR, FORBIDDEN, NOT_FOUND). 응답을 받지 못했으면 null 입니다.
    String? code,
  }) = _ScheduleException;
}
