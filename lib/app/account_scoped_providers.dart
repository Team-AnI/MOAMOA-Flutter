import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/core/network/auth_session.dart';
import 'package:moamoa/features/group/presentation/providers/group_archived_provider.dart';
import 'package:moamoa/features/group/presentation/providers/group_list_preferences_provider.dart';
import 'package:moamoa/features/group/presentation/providers/group_members_providers.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';

/// 로그인한 계정이 끝날 때(로그아웃·탈퇴·세션 만료) 계정별 상태를 한 곳에서 비웁니다.
///
/// `autoDispose` 가 아닌 Provider 는 앱이 켜져 있는 동안 계속 남아, 다른 계정으로 로그인하면
/// 이전 계정의 모임 목록 같은 데이터가 그대로 보일 수 있기 때문입니다.
///
/// - 비우는 때는 로그인한 상태가 끝나는 순간입니다. 토큰을 재발급할 때는 로그인 상태가 바뀌지 않으므로
///   목록과 설정을 비우지 않습니다.
/// - 비우면 그 Provider 에서 진행 중이던 요청의 늦은 응답도 버려져서, 새 계정의 상태를 덮지 않습니다.
/// - 같은 계정에서 새로고침이 실패하면 기존 목록을 유지하는 동작은 그대로입니다.
///
/// `App` 이 이 Provider 를 계속 구독해, 앱이 켜져 있는 동안 로그인 상태를 지켜봅니다.
final accountScopedResetProvider = Provider<void>((ref) {
  ref.listen(authSessionProvider, (previous, next) {
    final ended =
        previous == AuthSessionStatus.authenticated &&
        next != AuthSessionStatus.authenticated;
    if (ended) resetAccountScopedProviders(ref);
  });
});

/// 계정이 바뀔 때 비울 Provider 목록입니다. 계정별 데이터를 가진 Provider 를 새로 만들면 여기에 추가합니다.
///
/// 모임 쪽 `groupListPreferencesProvider`(고정·보관·순서)는 계정별 저장·복원이 정해지기 전까지
/// 로그인한 상태가 끝날 때 함께 비웁니다.
void resetAccountScopedProviders(Ref ref) {
  // 모임
  ref.invalidate(groupProvider);
  ref.invalidate(groupListPreferencesProvider);
  ref.invalidate(groupArchivedProvider);
  ref.invalidate(groupMyRoleProvider);
  ref.invalidate(groupMembersProvider);
  // 일정
  ref.invalidate(scheduleListProvider);
  ref.invalidate(scheduleDetailProvider);
}
