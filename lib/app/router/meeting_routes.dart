import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/group/presentation/group_routes.dart';
import '../../features/notice/presentation/notice_routes.dart';
import '../meeting/meeting_shell.dart';

/// 여러 기능의 모임 탭을 앱의 공통 탐색 영역에 조립합니다.
ShellRoute buildMeetingShellRoute({
  required GlobalKey<NavigatorState> rootNavigatorKey,
}) => ShellRoute(
  builder: (_, state, child) => MeetingShell(
    meetingId: state.meetingId,
    isNoticeTab: state.isNoticeTab,
    child: child,
  ),
  routes: [
    ...groupShellRoutes,
    ...noticeShellRoutes(rootNavigatorKey: rootNavigatorKey),
  ],
);

extension _MeetingRouteStateX on GoRouterState {
  int? get meetingId => int.tryParse(pathParameters['meetingId'] ?? '');

  bool get isNoticeTab => fullPath == '/meetings/:meetingId/notices';
}
