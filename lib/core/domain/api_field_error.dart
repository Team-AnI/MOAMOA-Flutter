import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_field_error.freezed.dart';

/// 입력 항목 하나의 검증 실패 이유 (error.details[] 의 항목, 통신규약 3장)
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
