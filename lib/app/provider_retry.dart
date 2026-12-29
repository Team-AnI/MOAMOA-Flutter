import 'package:moamoa/core/domain/app_failure.dart';

/// 앱 전체 Provider 의 재시도 규칙입니다. (`ProviderScope.retry`)
///
/// Riverpod 기본값은 예외면 무엇이든 점점 길게 여러 번 다시 시도해서, 403·404 처럼 다시 해도 같은 실패도
/// 오류 화면이 뜨기까지 30초 넘게 로딩만 보입니다.
/// 서버가 이유를 알려 준 실패는 바로 오류로 보여주고, 연결 실패·서버 오류처럼 다시 하면 될 수도 있는
/// [UnexpectedFailure] 만 0.5초 뒤 한 번 다시 시도합니다.
///
/// 시간 초과도 [UnexpectedFailure] 라서, 한 번만 다시 시도해야 오류 화면까지 최대 20.5초(10초 + 0.5초 + 10초)로 끝납니다.
Duration? appProviderRetry(int retryCount, Object error) {
  if (error is! UnexpectedFailure || retryCount >= _maxRetries) return null;
  return const Duration(milliseconds: 500);
}

const _maxRetries = 1;
