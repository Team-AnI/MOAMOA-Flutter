import 'package:flutter/material.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

/// 내 역할(관리자 여부) 조회에 실패했을 때 보여주는 다시 시도 버튼입니다.
///
/// 실패를 숨기면 관리자도 일반 구성원처럼 일정 만들기·수정·취소 버튼이 사라지므로,
/// 확인하지 못했다는 걸 알리고 다시 조회하게 합니다.
class ScheduleRoleRetryButton extends StatelessWidget {
  const ScheduleRoleRetryButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('schedule-role-retry-button'),
      onPressed: onPressed,
      tooltip: '권한 확인 다시 시도',
      icon: const Icon(Icons.refresh, color: MoaColors.textTertiary),
    );
  }
}
