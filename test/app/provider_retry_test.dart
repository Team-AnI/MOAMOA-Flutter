import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/app/provider_retry.dart';
import 'package:moamoa/core/domain/app_failure.dart';

void main() {
  group('appProviderRetry', () {
    test('서버가 알려 준 실패(403·404)는 다시 시도하지 않는다', () {
      expect(appProviderRetry(0, const AppFailure.forbidden()), isNull);
      expect(appProviderRetry(0, const AppFailure.notFound()), isNull);
    });

    test('UnexpectedFailure 는 0.5초 뒤 한 번 다시 시도한다', () {
      expect(
        appProviderRetry(0, const AppFailure.unexpected()),
        const Duration(milliseconds: 500),
      );
    });

    test('UnexpectedFailure 도 한 번 다시 시도한 뒤에는 멈춘다', () {
      expect(appProviderRetry(1, const AppFailure.unexpected()), isNull);
    });

    test('AppFailure 가 아닌 예외는 다시 시도하지 않는다', () {
      expect(appProviderRetry(0, Exception('알 수 없음')), isNull);
    });
  });
}
