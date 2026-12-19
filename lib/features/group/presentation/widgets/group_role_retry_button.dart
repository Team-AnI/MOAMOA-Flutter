import 'package:flutter/material.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

/// 내 역할(관리자 여부) 조회에 실패했을 때 보여주는 다시 시도 버튼입니다. 공지·일정 화면이 같이 씁니다.
///
/// 실패를 숨기면 관리자도 일반 구성원처럼 관리 버튼이 사라지므로,
/// 확인하지 못했다는 걸 알리고 다시 조회하게 합니다.
class GroupRoleRetryButton extends StatelessWidget {
  const GroupRoleRetryButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('group-role-retry-button'),
      onPressed: onPressed,
      tooltip: '권한 확인 다시 시도',
      icon: const Icon(Icons.refresh, color: MoaColors.textTertiary),
    );
  }
}
