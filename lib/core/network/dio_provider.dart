import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/token_storage.dart';
import 'api_response_interceptor.dart';
import 'auth_interceptor.dart';
import 'auth_session.dart';

/// 서버 주소. 앱 시작 때 `bootstrap()` 이 실행 환경 값으로 덮어씁니다.
final apiBaseUrlProvider = Provider<String>((ref) => '');

/// 모든 기능이 함께 쓰는 Dio. 서버 주소와 인증(토큰 첨부·재발급), 공통 응답의 data 꺼내기를 공통으로 처리합니다.
final dioProvider = Provider<Dio>((ref) {
  final options = BaseOptions(
    baseUrl: ref.watch(apiBaseUrlProvider),
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  );
  // 인증만 뺀 Dio. 재발급·재시도 응답도 같은 공통 응답 처리를 거칩니다.
  // AuthInterceptor 는 재시도 응답으로 요청을 끝내면서(ErrorInterceptorHandler.resolve) 뒤의 인터셉터를
  // 다시 부르지 않습니다. 그래서 재시도 응답의 data 는 여기 plainDio 의 인터셉터에서 한 번만 꺼냅니다.
  // 이 동작이 바뀌어 data 를 두 번 꺼내면 auth_interceptor_test 의 재시도 테스트가 실패합니다.
  final plainDio = Dio(options)
    ..interceptors.add(const ApiResponseInterceptor());
  return Dio(options)
    ..interceptors.add(
      AuthInterceptor(
        tokenStorage: ref.watch(tokenStorageProvider),
        plainDio: plainDio,
        onSessionExpired: () => ref.read(authSessionProvider.notifier).expire(),
      ),
    )
    ..interceptors.add(const ApiResponseInterceptor());
});
