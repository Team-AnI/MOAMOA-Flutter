import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/api_error_code.dart';

void main() {
  group('ApiErrorCode.fromServer', () {
    const serverCodes = {
      'VALIDATION_ERROR': ApiErrorCode.validation,
      'INPUT_ERROR': ApiErrorCode.input,
      'JSON_PARSE_ERROR': ApiErrorCode.jsonParse,
      'MISSING_REQUIRED_VALUE': ApiErrorCode.missingRequiredValue,
      'UNAUTHORIZED': ApiErrorCode.unauthorized,
      'FORBIDDEN': ApiErrorCode.forbidden,
      'NOT_FOUND': ApiErrorCode.notFound,
      'METHOD_NOT_ALLOWED': ApiErrorCode.methodNotAllowed,
      'CONFLICT': ApiErrorCode.conflict,
      'UNSUPPORTED_MEDIA_TYPE': ApiErrorCode.unsupportedMediaType,
      'UNPROCESSABLE_ENTITY': ApiErrorCode.unprocessableEntity,
      'INTERNAL_ERROR': ApiErrorCode.internal,
    };
    for (final MapEntry(:key, :value) in serverCodes.entries) {
      test('서버 code $key 는 ${value.name} 으로 바꾼다', () {
        expect(ApiErrorCode.fromServer(key), value);
      });
    }

    test('명세에 없는 code 는 unknown 으로 바꾼다', () {
      expect(
        ApiErrorCode.fromServer('TOO_MANY_REQUESTS'),
        ApiErrorCode.unknown,
      );
    });

    test('code 가 문자열이 아니면 unknown 으로 바꾼다', () {
      expect(ApiErrorCode.fromServer(404), ApiErrorCode.unknown);
    });
  });
}
