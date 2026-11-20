import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/jwt.dart';
import '../storage/token_storage.dart';

/// 로그인 상태
enum AuthSessionStatus {
  /// 로그인하지 않았습니다. 저장된 토큰이 없습니다. (처음 상태, 로그아웃·탈퇴 뒤)
  unauthorized,

  /// 로그인했고 토큰이 유효합니다.
  authenticated,

  /// 로그인했지만 토큰이 유효하지 않고, 리프레시 토큰까지 만료돼(재발급 401) 다시 로그인해야 합니다.
  ///
  /// 액세스 토큰이 유효하지 않은 것은 처음에는 알 수 없고, API 요청이 403(또는 401)으로 실패할 때 알게 됩니다.
  /// 이때 인터셉터가 재발급을 시도하고, 재발급까지 401 이면 이 상태가 됩니다.
  expired,
}

/// 앱을 켰을 때의 로그인 상태. 기본은 [AuthSessionStatus.unauthorized] 입니다.
///
/// 앱 시작 때(`bootstrap()`) 저장된 토큰이 있으면 [AuthSessionStatus.authenticated] 로 덮어씁니다.
/// 토큰이 만료됐으면 첫 요청에서 재발급하고, 재발급도 실패하면 [AuthSessionStatus.expired] 가 됩니다.
final initialAuthStatusProvider = Provider<AuthSessionStatus>(
  (ref) => AuthSessionStatus.unauthorized,
);

/// 로그인 상태를 담습니다. 처음에는 [initialAuthStatusProvider] 값입니다.
///
/// 앱 라우터가 이 상태를 보고 로그인하지 않았으면 로그인 화면으로 보냅니다.
///
/// 로그인·로그아웃은 토큰 저장·삭제와 상태 변경을 [signIn]·[signOut] 한 곳에서 함께 처리합니다.
/// 각각을 따로 하면 "토큰은 있는데 로그인 안 된 상태"가 생길 수 있기 때문입니다.
class AuthSession extends Notifier<AuthSessionStatus> {
  int _generation = 0;

  /// 지금 로그인 세션의 번호. 로그인·로그아웃·만료로 로그인 상태가 바뀔 때마다 올라갑니다.
  ///
  /// 로그인·로그아웃처럼 시간이 걸리는 요청은 시작할 때 이 번호를 기억해 두고, 끝난 뒤
  /// [signIn]·[signOut] 에 `startedAt` 으로 넘깁니다. 그 사이 번호가 바뀌었으면 이전 세션에서
  /// 시작한 늦은 결과이므로 새 세션의 토큰과 상태를 건드리지 않습니다.
  int get generation => _generation;

  @override
  AuthSessionStatus build() => ref.read(initialAuthStatusProvider);

  /// 로그인·회원가입으로 받은 [tokens] 를 저장하고 로그인한 상태로 바꿉니다.
  ///
  /// 요청을 시작한 뒤 로그인 상태가 바뀌었으면(다른 로그인·가입·로그아웃·만료) 아무것도 하지 않고
  /// false 를 돌려줍니다. 토큰을 저장하지 못하면 예외를 던지고 로그인 상태는 그대로입니다.
  Future<bool> signIn(Jwt tokens, {required int startedAt}) async {
    if (startedAt != _generation) return false;
    _generation++; // 같은 번호로 시작한 다른 요청이 끼어들지 못하게 먼저 올립니다.
    await ref.read(tokenStorageProvider).save(tokens);
    state = AuthSessionStatus.authenticated;
    return true;
  }

  /// 이 기기의 토큰을 지우고 로그인하지 않은 상태로 바꿉니다. (로그아웃·탈퇴·비밀번호 재설정 뒤)
  ///
  /// 요청을 시작한 뒤 로그인 상태가 바뀌었으면 아무것도 하지 않고 false 를 돌려줍니다.
  /// 토큰을 지우지 못하면 예외를 던지고 로그인 상태는 그대로입니다. 서버에서는 이미 끝난 일(탈퇴 등)이라
  /// 지우지 못해도 로그인하지 않은 상태로 바꿔야 하면 [ignoreClearFailure] 를 켭니다.
  Future<bool> signOut({
    required int startedAt,
    bool ignoreClearFailure = false,
  }) async {
    if (startedAt != _generation) return false;
    _generation++;
    try {
      await ref.read(tokenStorageProvider).clear();
    } on Exception {
      if (!ignoreClearFailure) rethrow;
    }
    state = AuthSessionStatus.unauthorized;
    return true;
  }

  /// 토큰 재발급까지 실패하면 인터셉터가 호출합니다.
  void expire() {
    _generation++;
    state = AuthSessionStatus.expired;
  }
}

final authSessionProvider = NotifierProvider<AuthSession, AuthSessionStatus>(
  AuthSession.new,
);
