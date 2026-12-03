import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/core/network/auth_session.dart';

import '../../domain/usecases/logout.dart';
import '../providers/auth_providers.dart';
import 'logout_state.dart';
import 'logout_status.dart';

/// 로그아웃 ViewModel (내 계정 화면)
///
/// 서버 요청이 실패해도 이 기기의 토큰을 지우고 로그아웃한 상태로 바꿉니다.
/// 이 기기의 토큰을 지우지 못하면 로그아웃한 것이 아니므로 상태를 바꾸지 않고 실패로 알립니다.
/// 요청하는 사이 다른 로그인·만료로 로그인 상태가 바뀌었으면 새 로그인 상태를 건드리지 않습니다.
class LogoutViewModel extends Notifier<LogoutState> {
  @override
  LogoutState build() => const LogoutState();

  /// 로그아웃합니다. 성공하면 앱 라우터가 로그인 화면으로 보냅니다.
  Future<void> logout() async {
    if (state.isSubmitting) return; // 중복 요청 방지
    state = const LogoutState(status: LogoutStatus.submitting);
    // 로그아웃하면 이 화면이 닫히므로 앱 전체 상태를 미리 꺼내 둡니다.
    final session = ref.read(authSessionProvider.notifier);
    final startedAt = session.generation;
    try {
      await ref.read(logoutProvider)(
        LogoutParams(isSameSession: () => session.generation == startedAt),
      );
      final signedOut = await session.signOut(startedAt: startedAt);
      if (!signedOut && ref.mounted) state = const LogoutState();
    } on Exception catch (error) {
      if (!ref.mounted) return;
      state = LogoutState(status: LogoutStatus.failure, error: error);
    }
  }
}
