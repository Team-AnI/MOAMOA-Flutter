import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/group/presentation/group_routes.dart';
import '../../features/notice/presentation/notice_routes.dart';
import '../../features/schedule/presentation/schedule_routes.dart';
import '../meeting/meeting_shell.dart';
import '../meeting/meeting_tab.dart';

/// 여러 기능의 모임 탭을 앱의 공통 탐색 영역에 조립합니다.
ShellRoute buildMeetingShellRoute({
  required GlobalKey<NavigatorState> rootNavigatorKey,
}) {
  final routesByTab = {
    MeetingTab.home: groupShellRoutes,
    MeetingTab.schedule: scheduleShellRoutes(
      rootNavigatorKey: rootNavigatorKey,
    ),
    MeetingTab.notice: noticeShellRoutes(rootNavigatorKey: rootNavigatorKey),
  };

  return ShellRoute(
    builder: (_, state, child) => MeetingShell(
      meetingId: int.tryParse(state.pathParameters['meetingId'] ?? ''),
      selectedTab: _selectedTab(state.fullPath, routesByTab),
      child: child,
    ),
    routes: [for (final routes in routesByTab.values) ...routes],
  );
}

MeetingTab _selectedTab(
  String? fullPath,
  Map<MeetingTab, List<GoRoute>> routesByTab,
) {
  for (final entry in routesByTab.entries) {
    for (final route in entry.value) {
      if (fullPath == route.path ||
          fullPath?.startsWith('${route.path}/') == true) {
        return entry.key;
      }
    }
  }
  throw StateError('모임 탭에 등록되지 않은 경로입니다: $fullPath');
}
