import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_field_error.dart';
import 'package:moamoa/core/errors/app_failure.dart';

void main() {
  const commonMessage = '일시적인 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.';

  group('AppFailureMessageX', () {
    for (final failure in const [
      AppFailure.unauthorized(message: '이메일 또는 비밀번호가 올바르지 않습니다.'),
      AppFailure.forbidden(message: '이메일 또는 비밀번호가 올바르지 않습니다.'),
      AppFailure.notFound(message: '이메일 또는 비밀번호가 올바르지 않습니다.'),
      AppFailure.conflict(message: '이메일 또는 비밀번호가 올바르지 않습니다.'),
      AppFailure.unprocessable(message: '이메일 또는 비밀번호가 올바르지 않습니다.'),
    ]) {
      test('${failure.runtimeType} 에 서버 문구가 있으면 그대로 보여준다', () {
        expect(failure.userMessage, '이메일 또는 비밀번호가 올바르지 않습니다.');
      });
    }

    test('서버 문구가 없으면 공통 문구를 보여준다', () {
      expect(const AppFailure.notFound().userMessage, commonMessage);
    });

    test('unexpected 는 공통 문구를 보여준다', () {
      expect(const AppFailure.unexpected().userMessage, commonMessage);
    });

    test('검증 실패는 첫 항목의 이유를 보여주고, 항목이 없으면 서버 문구를 보여준다', () {
      const withDetails = AppFailure.validation(
        message: '요청값 검증에 실패했습니다.',
        details: [
          ApiFieldError(field: 'title', reason: '제목은 50자 이하여야 합니다.'),
          ApiFieldError(field: 'startAt', reason: '시작 일시는 필수입니다.'),
        ],
      );
      const withoutDetails = AppFailure.validation(
        message: '시작 일시는 현재 시각 이후여야 합니다.',
      );

      expect(withDetails.userMessage, '제목은 50자 이하여야 합니다.');
      expect(withoutDetails.userMessage, '시작 일시는 현재 시각 이후여야 합니다.');
    });

    test('검증 실패 이유가 비어 있으면 건너뛰고, 모두 비어 있으면 서버 문구를 보여준다', () {
      const withBlankFirst = AppFailure.validation(
        message: '요청값 검증에 실패했습니다.',
        details: [
          ApiFieldError(field: 'title', reason: ''),
          ApiFieldError(field: 'startAt', reason: '시작 일시는 필수입니다.'),
        ],
      );
      const allBlank = AppFailure.validation(
        message: '요청값 검증에 실패했습니다.',
        details: [ApiFieldError(field: 'title', reason: ' ')],
      );

      expect(withBlankFirst.userMessage, '시작 일시는 필수입니다.');
      expect(allBlank.userMessage, '요청값 검증에 실패했습니다.');
    });

    test('검증 실패에 이유도 서버 문구도 없으면 공통 문구를 보여준다', () {
      expect(const AppFailure.validation().userMessage, commonMessage);
    });
  });

  group('ValidationFailureX', () {
    test('항목 이름으로 검증 실패 이유를 찾고, 없으면 null 을 돌려준다', () {
      const failure = ValidationFailure(
        details: [ApiFieldError(field: 'email', reason: '이메일 형식이 아닙니다.')],
      );

      expect(failure.reasonFor('email'), '이메일 형식이 아닙니다.');
      expect(failure.reasonFor('password'), isNull);
    });
  });
}
