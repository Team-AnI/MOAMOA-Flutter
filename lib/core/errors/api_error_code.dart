/// 서버 실패 응답의 error.code (API 명세 공통 사항, 통신규약 5장) + 앱에서 생기는 경우
///
/// 기능별로 다르게 처리할 이유(예: 이미 가입한 모임)는 각 기능에서 이 코드를 보고 정합니다.
/// 화면 문구는 [ApiExceptionMessageX.userMessage] 가 통신규약의 "사용자 문구" 기준으로 정합니다.
enum ApiErrorCode {
  validation,
  input,
  missingRequiredValue,
  jsonParse,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  unprocessableEntity,

  /// 405. 앱 구현 오류로만 생깁니다.
  methodNotAllowed,

  /// 415. 앱 구현 오류로만 생깁니다.
  unsupportedMediaType,

  /// 500. 서버 내부 오류입니다.
  internal,

  /// 응답 자체를 받지 못했습니다. (연결 실패, 시간 초과, 요청 취소 등)
  network,

  /// 응답은 받았지만 형식이 다르거나 명세에 없는 코드입니다.
  unknown;

  /// 서버의 error.code 값을 바꿉니다. 모르는 값이면 [unknown] 입니다.
  static ApiErrorCode fromServer(Object? value) => switch (value) {
    'VALIDATION_ERROR' => ApiErrorCode.validation,
    'INPUT_ERROR' => ApiErrorCode.input,
    'MISSING_REQUIRED_VALUE' => ApiErrorCode.missingRequiredValue,
    'JSON_PARSE_ERROR' => ApiErrorCode.jsonParse,
    'UNAUTHORIZED' => ApiErrorCode.unauthorized,
    'FORBIDDEN' => ApiErrorCode.forbidden,
    'NOT_FOUND' => ApiErrorCode.notFound,
    'CONFLICT' => ApiErrorCode.conflict,
    'UNPROCESSABLE_ENTITY' => ApiErrorCode.unprocessableEntity,
    'METHOD_NOT_ALLOWED' => ApiErrorCode.methodNotAllowed,
    'UNSUPPORTED_MEDIA_TYPE' => ApiErrorCode.unsupportedMediaType,
    'INTERNAL_ERROR' => ApiErrorCode.internal,
    _ => ApiErrorCode.unknown,
  };

  /// 본문에 error.code 가 없을 때 HTTP 상태 코드로 정합니다.
  static ApiErrorCode fromStatusCode(int? statusCode) => switch (statusCode) {
    401 => ApiErrorCode.unauthorized,
    403 => ApiErrorCode.forbidden,
    404 => ApiErrorCode.notFound,
    409 => ApiErrorCode.conflict,
    405 => ApiErrorCode.methodNotAllowed,
    415 => ApiErrorCode.unsupportedMediaType,
    422 => ApiErrorCode.unprocessableEntity,
    500 => ApiErrorCode.internal,
    _ => ApiErrorCode.unknown,
  };
}
