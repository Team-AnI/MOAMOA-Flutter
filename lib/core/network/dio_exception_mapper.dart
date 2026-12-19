import 'package:dio/dio.dart';

import '../domain/api_field_error.dart';
import '../domain/app_failure.dart';
import 'api_error_code.dart';

/// Dio 오류를 [AppFailure] 로 바꿉니다.
///
/// 각 기능의 Repository 구현체가 DataSource 호출을 감싸서 씁니다. DataSource 에서는 예외를 잡지 않습니다.
extension DioExceptionMapperX on DioException {
  AppFailure toAppFailure() {
    final response = this.response;
    // 응답을 받지 못했거나(연결 실패·시간 초과·요청 취소), 받았지만 본문을 해석하지 못했습니다.
    // (잘못된 JSON 은 FormatException, 최상위 타입이 다르면 TypeError 를 Dio 가 response 없이 넘깁니다.)
    // 통신규약 5장은 둘 다 공통 문구라 구분하지 않습니다.
    if (response == null) return const UnexpectedFailure();

    final body = response.data;
    // 디코더 설정에 따라 Map<dynamic, dynamic> 으로 올 수 있어 Map 으로 검사합니다.
    final errorBody = body is Map ? body['error'] : null;
    final code = errorBody is Map ? errorBody['code'] : null;
    final rawMessage = errorBody is Map ? errorBody['message'] : null;
    final message = rawMessage is String ? rawMessage : null;
    final details = errorBody is Map ? errorBody['details'] : null;

    // 실패 응답에 code 가 없으면 HTTP 상태 코드로 보완합니다.
    if (code == null) return _fromStatusCode(response.statusCode, message);

    return switch (ApiErrorCode.fromServer(code)) {
      ApiErrorCode.validation || ApiErrorCode.input => ValidationFailure(
        message: message,
        details: _fieldErrors(details),
      ),
      ApiErrorCode.unauthorized => UnauthorizedFailure(message: message),
      ApiErrorCode.forbidden => ForbiddenFailure(message: message),
      ApiErrorCode.notFound => NotFoundFailure(message: message),
      ApiErrorCode.conflict => ConflictFailure(message: message),
      ApiErrorCode.unprocessableEntity => UnprocessableFailure(
        message: message,
      ),
      // 통신규약 5장에서 공통 문구를 쓰는 code 와 명세에 없는 code
      ApiErrorCode.jsonParse ||
      ApiErrorCode.missingRequiredValue ||
      ApiErrorCode.methodNotAllowed ||
      ApiErrorCode.unsupportedMediaType ||
      ApiErrorCode.internal ||
      ApiErrorCode.unknown => const UnexpectedFailure(),
    };
  }

  /// 400 은 원인이 여러 가지(검증·JSON·필수 값)라 정할 수 없어 [UnexpectedFailure] 로 둡니다.
  AppFailure _fromStatusCode(int? statusCode, String? message) =>
      switch (statusCode) {
        401 => UnauthorizedFailure(message: message),
        403 => ForbiddenFailure(message: message),
        404 => NotFoundFailure(message: message),
        409 => ConflictFailure(message: message),
        422 => UnprocessableFailure(message: message),
        _ => const UnexpectedFailure(),
      };

  /// error.details 를 항목별 이유로 바꿉니다. 없거나(키가 빠짐) 형식이 다른 항목은 건너뜁니다.
  List<ApiFieldError> _fieldErrors(Object? details) => [
    if (details is List)
      for (final detail in details)
        if (detail is Map &&
            detail['field'] is String &&
            detail['reason'] is String)
          ApiFieldError(
            field: detail['field'] as String,
            reason: detail['reason'] as String,
          ),
  ];
}
