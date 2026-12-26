import 'dart:async';

import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/features/auth/domain/repositories/auth_repository.dart';

/// 서버 대신 요청을 기록하는 테스트용 저장소
class FakeAuthRepository implements AuthRepository {
  /// 로그인을 요청한 이메일·비밀번호 (호출 순서대로)
  final List<({String email, String password})> logins = [];

  /// 값이 있으면 모든 요청이 이 예외로 실패합니다.
  Exception? error;

  /// 값이 있으면 응답을 complete 될 때까지 붙잡아 둡니다.
  Completer<void>? gate;

  /// 로그인 성공 시 돌려줄 토큰
  Jwt nextTokens = const Jwt(
    accessToken: 'test-access',
    refreshToken: 'test-refresh',
  );

  @override
  Future<Jwt> login({required String email, required String password}) async {
    logins.add((email: email, password: password));
    await gate?.future;
    if (error != null) throw error!;
    return nextTokens;
  }
}
