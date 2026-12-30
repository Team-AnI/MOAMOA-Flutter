import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/core/storage/token_storage.dart';

/// 테스트용 인메모리 토큰 저장소
class InMemoryTokenStorage implements TokenStorage {
  Jwt? _stored;

  /// 저장된 토큰
  Jwt? get stored => _stored;

  @override
  Future<Jwt?> read() async => _stored;

  @override
  Future<void> save(Jwt tokens) async => _stored = tokens;

  @override
  Future<void> clear() async => _stored = null;

  @override
  Future<bool> saveIfUnchanged({
    required String refreshToken,
    required Jwt tokens,
  }) async {
    if (_stored?.refreshToken != refreshToken) return false;
    _stored = tokens;
    return true;
  }

  @override
  Future<bool> clearIfUnchanged({required String refreshToken}) async {
    if (_stored?.refreshToken != refreshToken) return false;
    _stored = null;
    return true;
  }
}
