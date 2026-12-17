import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/group/presentation/providers/group_providers.dart';
import '../../features/group/presentation/widgets/group_design.dart';
import '../../features/group/presentation/widgets/group_icon.dart';

class MeetingTabs extends ConsumerWidget {
  const MeetingTabs({
    super.key,
    required this.meetingId,
    required this.isNoticeTab,
  });

  final int? meetingId;
  final bool isNoticeTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(
      groupProvider.select((state) => state.currentGroup?.group.id),
    );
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
            icon: 'home',
            label: '홈',
            useGo: true,
            isSelected: !isNoticeTab,
            route: selectedId == id ? '/groups/home' : '/groups',
          ),
          _HomeTab(
            icon: 'home_calendar',
            label: '일정',
            route: id == null ? null : '/meetings/$id/schedules',
          ),
          _HomeTab(
            icon: 'home_megaphone',
            label: '공지',
            isSelected: isNoticeTab,
            route: id == null ? null : '/meetings/$id/notices',
          ),
          const _HomeTab(
            icon: 'wallet',
            label: '회비',
            route: null,
            isComingSoon: true,
          ),
          const _HomeTab(
            icon: 'home_user',
            label: '내 정보',
            route: null,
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
    required this.route,
    this.isSelected = false,
    this.useGo = false,
    this.isComingSoon = false,
  });

  final String icon;
  final String label;
  final String? route;
  final bool isSelected;
  final bool useGo;
  final bool isComingSoon;

  Color get foregroundColor => isSelected ? GroupDesign.ink : GroupDesign.muted;

  bool get canNavigate => route != null;

  bool get isEnabled => isSelected || canNavigate;

  String get tooltip {
    if (isSelected) return label;
    if (isComingSoon) return '$label · 준비 중';
    return canNavigate ? label : '모임을 선택해주세요';
  }

  VoidCallback? _onTap(BuildContext context) {
    if (!canNavigate || isSelected) return null;
    return () {
      if (useGo) {
        context.go(route!);
      } else {
        context.push(route!);
      }
    };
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
          onTap: _onTap(context),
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
