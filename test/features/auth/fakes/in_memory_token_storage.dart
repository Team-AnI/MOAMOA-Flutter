import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/core/storage/token_storage.dart';

/// 기기 저장소 대신 메모리에 토큰을 담는 테스트용 토큰 저장소
class InMemoryTokenStorage implements TokenStorage {
  InMemoryTokenStorage([this.tokens]);

  /// 지금 저장된 토큰. 없으면 null
  Jwt? tokens;

  @override
  Future<Jwt?> read() async => tokens;

  @override
  Future<void> save(Jwt tokens) async => this.tokens = tokens;

  @override
  Future<void> clear() async => tokens = null;

  @override
  Future<bool> saveIfUnchanged({
    required String refreshToken,
    required Jwt tokens,
  }) async {
    if (this.tokens?.refreshToken != refreshToken) return false;
    this.tokens = tokens;
    return true;
  }

  @override
  Future<bool> clearIfUnchanged({required String refreshToken}) async {
    if (tokens?.refreshToken != refreshToken) return false;
    tokens = null;
    return true;
  }
}
