import 'package:freezed_annotation/freezed_annotation.dart';

import 'api_error_code.dart';

part 'api_exception.freezed.dart';

/// 서버 요청이 실패했을 때 Repository 가 던지는 공통 예외
///
/// 서버 실패 응답 { error: { code, message, details } } 를 담습니다. (통신규약 3장)
/// 서버 message 는 사용자에게 보여줄 문구입니다. 화면에는 [ApiExceptionMessageX.userMessage] 를 씁니다.
@freezed
abstract class ApiException with _$ApiException implements Exception {
  const factory ApiException({
    required ApiErrorCode code,

    /// 서버가 보낸 안내 문구. 응답을 받지 못했거나 문구가 없으면 null 입니다.
    String? message,

    /// 입력 항목별 검증 실패 이유. VALIDATION_ERROR 에만 있고, 없으면 빈 목록입니다.
    @Default(<ApiFieldError>[]) List<ApiFieldError> details,
  }) = _ApiException;
}

/// 입력 항목 하나의 검증 실패 이유 (error.details[] 의 항목)
///
/// rejectedValue 는 비밀번호·이메일 등에서 서버가 가려 보내므로 담지 않습니다.
@freezed
abstract class ApiFieldError with _$ApiFieldError {
  const factory ApiFieldError({
    /// 요청 필드 이름 (예: name, email)
    required String field,

    /// 화면에 보여줄 이유 (예: "모임 이름은 필수입니다.")
    required String reason,
  }) = _ApiFieldError;
}

/// 화면에 보여줄 안내 문구 (통신규약 5장 "사용자 문구")
extension ApiExceptionMessageX on ApiException {
  /// - 앱·서버 구현 오류로만 생기는 코드(JSON 파싱, 필수 값 누락, 405, 415, 500)는 서버 문구 대신 공통 문구
  /// - 검증 실패는 비어 있지 않은 첫 항목의 이유, 그런 항목이 없으면 서버 문구
  /// - 그 밖에는 서버 문구, 없으면 코드별 기본 문구
  String get userMessage {
    if (code.usesCommonMessage) return code.defaultMessage;
    if (code == ApiErrorCode.validation) {
      for (final detail in details) {
        if (detail.reason.trim().isNotEmpty) return detail.reason;
      }
    }
    return message ?? code.defaultMessage;
  }

  /// [field] 입력 항목의 검증 실패 이유. 없으면 null 입니다. 입력 칸 아래 문구에 씁니다.
  String? reasonFor(String field) {
    for (final detail in details) {
      if (detail.field == field) return detail.reason;
    }
    return null;
  }
}

/// 서버 문구가 없을 때(또는 공통 문구를 쓸 때) 쓰는 기본 안내 문구
extension ApiErrorCodeMessageX on ApiErrorCode {
  /// 정상 사용 중에는 나오지 않는 코드라 서버 문구 대신 공통 문구를 보여줍니다. (통신규약 5장)
  bool get usesCommonMessage => switch (this) {
    ApiErrorCode.jsonParse ||
    ApiErrorCode.missingRequiredValue ||
    ApiErrorCode.methodNotAllowed ||
    ApiErrorCode.unsupportedMediaType ||
    ApiErrorCode.internal => true,
    _ => false,
  };

  String get defaultMessage => switch (this) {
    ApiErrorCode.network => '네트워크 연결을 확인해주세요.',
    _ => '일시적인 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.',
  };
}
