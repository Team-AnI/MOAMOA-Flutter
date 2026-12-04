import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';

void main() {
  group('ApiExceptionMessageX', () {
    const commonMessage = '일시적인 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.';

    test('서버 문구가 있으면 그대로 보여준다', () {
      const exception = ApiException(
        code: ApiErrorCode.notFound,
        message: '공지사항을 찾을 수 없습니다.',
      );

      expect(exception.userMessage, '공지사항을 찾을 수 없습니다.');
    });

    test('응답을 받지 못했으면 네트워크 확인을 안내한다', () {
      const exception = ApiException(code: ApiErrorCode.network);

      expect(exception.userMessage, '네트워크 연결을 확인해주세요.');
    });

    test('서버 문구가 없으면 공통 문구를 보여준다', () {
      const exception = ApiException(code: ApiErrorCode.unknown);

      expect(exception.userMessage, commonMessage);
    });

    // 통신규약 5장: 정상 사용 중에는 나오지 않는 코드는 서버 문구 대신 공통 문구
    for (final code in [
      ApiErrorCode.jsonParse,
      ApiErrorCode.missingRequiredValue,
      ApiErrorCode.methodNotAllowed,
      ApiErrorCode.unsupportedMediaType,
      ApiErrorCode.internal,
    ]) {
      test('${code.name} 은 서버 문구가 있어도 공통 문구를 보여준다', () {
        final exception = ApiException(
          code: code,
          message: '서버 내부 오류가 발생했습니다.',
        );

        expect(exception.userMessage, commonMessage);
      });
    }

    test('검증 실패는 첫 항목의 이유를 보여주고, 항목이 없으면 서버 문구를 보여준다', () {
      const withDetails = ApiException(
        code: ApiErrorCode.validation,
        message: '요청값 검증에 실패했습니다.',
        details: [
          ApiFieldError(field: 'title', reason: '제목은 50자 이하여야 합니다.'),
          ApiFieldError(field: 'startAt', reason: '시작 일시는 필수입니다.'),
        ],
      );
      const withoutDetails = ApiException(
        code: ApiErrorCode.validation,
        message: '시작 일시는 현재 시각 이후여야 합니다.',
      );

      expect(withDetails.userMessage, '제목은 50자 이하여야 합니다.');
      expect(withoutDetails.userMessage, '시작 일시는 현재 시각 이후여야 합니다.');
    });

    test('검증 실패 이유가 비어 있으면 건너뛰고, 모두 비어 있으면 서버 문구를 보여준다', () {
      const withBlankFirst = ApiException(
        code: ApiErrorCode.validation,
        message: '요청값 검증에 실패했습니다.',
        details: [
          ApiFieldError(field: 'title', reason: ''),
          ApiFieldError(field: 'startAt', reason: '시작 일시는 필수입니다.'),
        ],
      );
      const allBlank = ApiException(
        code: ApiErrorCode.validation,
        message: '요청값 검증에 실패했습니다.',
        details: [ApiFieldError(field: 'title', reason: ' ')],
      );

      expect(withBlankFirst.userMessage, '시작 일시는 필수입니다.');
      expect(allBlank.userMessage, '요청값 검증에 실패했습니다.');
    });

    test('항목 이름으로 검증 실패 이유를 찾는다', () {
      const exception = ApiException(
        code: ApiErrorCode.validation,
        details: [ApiFieldError(field: 'email', reason: '이메일 형식이 아닙니다.')],
      );

      expect(exception.reasonFor('email'), '이메일 형식이 아닙니다.');
      expect(exception.reasonFor('password'), isNull);
    });
  });
}
