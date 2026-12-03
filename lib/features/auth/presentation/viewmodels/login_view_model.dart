import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/core/network/auth_session.dart';

import '../../domain/usecases/login_with_email.dart';
import '../providers/auth_providers.dart';
import 'login_state.dart';
import 'login_status.dart';

/// 로그인 ViewModel
///
/// 요청 결과는 반환하지 않고 [LoginState] 의 단계로 알립니다.
/// 성공하면 받은 토큰을 저장하고 앱 전체 로그인 상태([AuthSession])를 로그인한 상태로 바꿉니다.
/// 요청하는 사이 다른 로그인·가입·로그아웃으로 로그인 상태가 바뀌었으면 이 결과는 버립니다.
class LoginViewModel extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  /// [email]·[password] 로 로그인합니다.
  Future<void> login({required String email, required String password}) async {
    if (state.isSubmitting) return; // 중복 요청 방지
    state = const LoginState(status: LoginStatus.submitting);
    // 앱 전체 상태라 이 화면이 닫혀도 바꿀 수 있도록 미리 꺼내 둡니다.
    final session = ref.read(authSessionProvider.notifier);
    final startedAt = session.generation;
    try {
      final tokens = await ref.read(loginWithEmailProvider)(
        LoginWithEmailParams(email: email, password: password),
      );
      final signedIn = await session.signIn(tokens, startedAt: startedAt);
      if (!ref.mounted) return;
      state = signedIn
          ? const LoginState(status: LoginStatus.success)
          : const LoginState();
    } on Exception catch (error) {
      if (!ref.mounted) return;
      state = LoginState(status: LoginStatus.failure, error: error);
    }
  }
}
