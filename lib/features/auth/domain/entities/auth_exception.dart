import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_exception.freezed.dart';

/// 인증 기능에서 화면에 보여줄 수 있는 예외
///
/// 서버 오류(API 명세의 error.code / error.message)와
/// 입력값 검증 실패를 모두 이 예외로 전달합니다.
@freezed
abstract class AuthException with _$AuthException implements Exception {
  const factory AuthException(
    /// 사용자에게 보여줄 메시지
    String message, {

    /// 서버 오류 코드 (예: VALIDATION_ERROR, UNAUTHORIZED, NOT_FOUND)
    String? code,
  }) = _AuthException;
}
