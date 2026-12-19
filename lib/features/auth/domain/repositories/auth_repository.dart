import 'package:moamoa/core/storage/jwt.dart';

/// 회원·인증 (API 7)
///
/// 실패하면 ApiException 을 던집니다.
abstract interface class AuthRepository {
  /// 7-2 로그인. 성공하면 받은 토큰을 돌려줍니다. (저장은 하지 않습니다)
  ///
  /// 이메일·비밀번호가 틀렸거나 탈퇴한 사용자면 unauthorized 오류입니다. (무엇이 틀렸는지 구분하지 않음)
  Future<Jwt> login({required String email, required String password});
}
