import 'package:freezed_annotation/freezed_annotation.dart';

import 'api_error_code.dart';
import 'app_exception.dart';

part 'api_exception.freezed.dart';

/// 서버 요청이 실패했을 때 Repository 가 던지는 공통 예외
///
/// 서버 실패 응답 { error: { code, message, details } } 를 담습니다. (통신규약 3장)
/// 공통 필드(code·message)는 [AppException] 이 갖고, 여기서는 검증 실패 항목 [details] 만 더합니다.
/// 화면에는 [userMessage] 를 씁니다.
class ApiException extends AppException {
  const ApiException({
    required super.code,
    super.message,
    this.details = const <ApiFieldError>[],
  });

  /// 입력 항목별 검증 실패 이유. VALIDATION_ERROR 에만 있고, 없으면 빈 목록입니다.
  final List<ApiFieldError> details;

  /// 검증 실패는 비어 있지 않은 첫 항목의 이유를 보여주고, 그런 항목이 없으면 공통 규칙을 따릅니다.
  @override
  String get userMessage {
    if (code == ApiErrorCode.validation) {
      for (final detail in details) {
        if (detail.reason.trim().isNotEmpty) return detail.reason;
      }
    }
    return super.userMessage;
  }

  /// [field] 입력 항목의 검증 실패 이유. 없으면 null 입니다. 입력 칸 아래 문구에 씁니다.
  String? reasonFor(String field) {
    for (final detail in details) {
      if (detail.field == field) return detail.reason;
    }
    return null;
  }

  @override
  List<Object?> get props => [...super.props, details];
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
