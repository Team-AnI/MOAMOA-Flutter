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
}) => ShellRoute(
  builder: (_, state, child) => MeetingShell(
    meetingId: state.meetingId,
    selectedTab: state.selectedTab,
    child: child,
  ),
  routes: [
    ...groupShellRoutes,
    ...scheduleShellRoutes(rootNavigatorKey: rootNavigatorKey),
    ...noticeShellRoutes(rootNavigatorKey: rootNavigatorKey),
  ],
);

extension _MeetingRouteStateX on GoRouterState {
  int? get meetingId => int.tryParse(pathParameters['meetingId'] ?? '');

  MeetingTab get selectedTab => switch (fullPath) {
    final path?
        when path == '/meetings/:meetingId/notices' ||
            path.startsWith('/meetings/:meetingId/notices/') =>
      MeetingTab.notice,
    final path?
        when path == '/meetings/:meetingId/schedules' ||
            path.startsWith('/meetings/:meetingId/schedules/') =>
      MeetingTab.schedule,
    _ => MeetingTab.home,
  };
}
