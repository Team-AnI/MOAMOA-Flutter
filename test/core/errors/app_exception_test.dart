import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/app_exception.dart';

/// 기능 예외처럼 공통 부모를 상속하고 필드 하나를 더한 테스트용 예외
class _RetryableException extends AppException {
  const _RetryableException({
    required super.code,
    super.message,
    required this.canRetry,
  });

  final bool canRetry;

  @override
  List<Object?> get props => [...super.props, canRetry];
}

void main() {
  group('AppException', () {
    const commonMessage = '일시적인 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.';

    test('서버 문구가 있으면 그대로 보여준다', () {
      const exception = _RetryableException(
        code: ApiErrorCode.notFound,
        message: '일정을 찾을 수 없습니다.',
        canRetry: false,
      );

      expect(exception.userMessage, '일정을 찾을 수 없습니다.');
    });

    test('서버 문구가 없으면 코드별 기본 문구를 보여준다', () {
      const network = _RetryableException(
        code: ApiErrorCode.network,
        canRetry: true,
      );
      const unknown = _RetryableException(
        code: ApiErrorCode.unknown,
        canRetry: true,
      );

      expect(network.userMessage, '네트워크 연결을 확인해주세요.');
      expect(unknown.userMessage, commonMessage);
    });

    test('구현 오류로만 생기는 코드는 서버 문구가 있어도 공통 문구를 보여준다', () {
      const exception = _RetryableException(
        code: ApiErrorCode.internal,
        message: '서버 내부 오류가 발생했습니다.',
        canRetry: true,
      );

      expect(exception.userMessage, commonMessage);
    });

    // const 로 만들면 같은 값끼리 같은 객체가 되므로, == 를 확인하려고 매번 새로 만듭니다.
    _RetryableException conflict({required bool canRetry}) =>
        _RetryableException(
          code: ApiErrorCode.conflict,
          message: '이미 처리된 요청입니다.',
          canRetry: canRetry,
        );

    test('공통 필드와 더한 필드가 모두 같으면 같은 예외로 본다', () {
      expect(conflict(canRetry: false), conflict(canRetry: false));
    });

    test('더한 필드가 다르면 다른 예외로 본다', () {
      expect(conflict(canRetry: true), isNot(conflict(canRetry: false)));
    });

    test('문자열로 바꾸면 공통 필드와 더한 필드 값이 함께 나온다', () {
      final text = conflict(canRetry: true).toString();

      expect(text, contains('conflict'));
      expect(text, contains('이미 처리된 요청입니다.'));
      expect(text, contains('true'));
    });
  });
}
