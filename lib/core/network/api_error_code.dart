/// 서버 실패 응답의 error.code (통신규약 5장)
///
/// code 값은 클라이언트와의 계약이라 바뀌지 않습니다. 서버 문자열은 여기에만 적습니다.
enum ApiErrorCode {
  validation('VALIDATION_ERROR'),
  input('INPUT_ERROR'),
  jsonParse('JSON_PARSE_ERROR'),
  missingRequiredValue('MISSING_REQUIRED_VALUE'),
  unauthorized('UNAUTHORIZED'),
  forbidden('FORBIDDEN'),
  notFound('NOT_FOUND'),
  methodNotAllowed('METHOD_NOT_ALLOWED'),
  conflict('CONFLICT'),
  unsupportedMediaType('UNSUPPORTED_MEDIA_TYPE'),
  unprocessableEntity('UNPROCESSABLE_ENTITY'),
  internal('INTERNAL_ERROR'),

  /// 명세에 없는 code. 서버가 새 code 를 보내도 실패 처리가 깨지지 않게 받습니다.
  unknown(null);

  const ApiErrorCode(this.serverValue);

  /// 서버가 보내는 문자열. [unknown] 은 없습니다.
  final String? serverValue;

  /// 서버의 error.code 를 바꿉니다. 문자열이 아니거나 명세에 없는 값이면 [unknown] 입니다.
  static ApiErrorCode fromServer(Object value) => values.firstWhere(
    (code) => code.serverValue != null && code.serverValue == value,
    orElse: () => unknown,
  );
}
