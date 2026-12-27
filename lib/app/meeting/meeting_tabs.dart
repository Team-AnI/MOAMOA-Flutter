import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/group/presentation/providers/group_providers.dart';
import '../../features/group/presentation/viewmodels/group_state.dart';
import '../../features/group/presentation/widgets/group_design.dart';
import '../../features/group/presentation/widgets/group_icon.dart';
import 'meeting_navigation.dart';
import 'meeting_tab.dart';

class MeetingTabs extends ConsumerWidget {
  const MeetingTabs({
    super.key,
    required this.meetingId,
    required this.selectedTab,
  });

  final int? meetingId;
  final MeetingTab selectedTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(
      groupProvider.select((state) => state.currentGroup?.group.id),
    );
    final busy = ref.watch(groupProvider.select((state) => state.isBusy));
    final id = meetingId ?? selectedId;
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: GroupDesign.fill)),
      ),
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
      child: Row(
        children: [
          _HomeTab(
            icon: selectedTab.homeIcon,
            label: '홈',
            isSelected: selectedTab == MeetingTab.home,
            disabledTooltip: '모임 정보를 불러오는 중',
            onTap: busy
                ? null
                : () => openMeetingHome(
                    context: context,
                    ref: ref,
                    meetingId: id,
                  ),
          ),
          _HomeTab(
            icon: selectedTab.scheduleIcon,
            label: '일정',
            isSelected: selectedTab == MeetingTab.schedule,
            onTap: id == null
                ? null
                : () => context.go('/meetings/$id/schedules'),
          ),
          _HomeTab(
            icon: 'home_megaphone',
            label: '공지',
            isSelected: selectedTab == MeetingTab.notice,
            onTap: id == null
                ? null
                : () => context.go('/meetings/$id/notices'),
          ),
          const _HomeTab(
            icon: 'wallet',
            label: '회비',
            onTap: null,
            isComingSoon: true,
          ),
          const _HomeTab(
            icon: 'home_user',
            label: '내 정보',
            onTap: null,
            isComingSoon: true,
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isSelected = false,
    this.isComingSoon = false,
    this.disabledTooltip = '모임을 선택해주세요',
  });

  final String icon;
  final String label;
  final VoidCallback? onTap;
  final bool isSelected;
  final bool isComingSoon;
  final String disabledTooltip;

  Color get foregroundColor => isSelected ? GroupDesign.ink : GroupDesign.muted;

  bool get isEnabled => isSelected || onTap != null;

  String get tooltip {
    if (isSelected) return label;
    if (isComingSoon) return '$label · 준비 중';
    return onTap != null ? label : disabledTooltip;
  }

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      selected: isSelected,
      enabled: isEnabled,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: isSelected ? null : onTap,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GroupIcon(icon, size: 24, color: foregroundColor),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: GroupDesign.tab.copyWith(color: foregroundColor),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
