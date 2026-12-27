import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/current_group.dart';
import '../providers/group_providers.dart';
import '../viewmodels/group_display.dart';
import '../widgets/group_design.dart';
import '../widgets/group_icon.dart';

/// 모임 쉘 안에 표시하는 홈 콘텐츠입니다.
class GroupHomePage extends ConsumerWidget {
  const GroupHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasCurrentGroup = ref.watch(
      groupProvider.select((state) => state.currentGroup != null),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: hasCurrentGroup
          ? const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MembersHeader(),
                SizedBox(height: 8),
                _MemberSummary(),
              ],
            )
          : const Text('내 모임 목록에서 모임을 선택해주세요.', style: GroupDesign.body),
    );
  }
}

class _MembersHeader extends ConsumerWidget {
  const _MembersHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupId = ref.watch(
      groupProvider.select((state) => state.currentGroup?.group.id),
    );
    return Row(
      children: [
        const Expanded(child: Text('구성원', style: GroupDesign.heading)),
        Tooltip(
          message: '구성원 목록',
          child: TextButton(
            onPressed: groupId == null
                ? null
                : () => context.push('/groups/$groupId/members'),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('전체 보기', style: GroupDesign.sub),
                SizedBox(width: 2),
                GroupIcon('chevron', size: 14, color: GroupDesign.secondary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MemberSummary extends ConsumerWidget {
  const _MemberSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(
      groupProvider.select((state) => state.currentGroup),
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GroupDesign.fill,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: GroupDesign.tint,
              shape: BoxShape.circle,
            ),
            child: const GroupIcon('users', size: 18, color: GroupDesign.blue),
          ),
          const Spacer(),
          Text(current.memberSummaryText, style: current.memberSummaryStyle),
        ],
      ),
    );
  }
}

extension _CurrentGroupSummaryX on CurrentGroup? {
  String get memberSummaryText => this?.group.memberCountText ?? '구성원';

  TextStyle get memberSummaryStyle => GroupDesign.sub.copyWith(
    fontWeight: FontWeight.w600,
    color: this?.canViewInviteCode ?? false
        ? GroupDesign.blue
        : GroupDesign.ink,
  );
}
