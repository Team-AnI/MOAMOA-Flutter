import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'pages/schedule_create_page.dart';
import 'pages/schedule_detail_page.dart';
import 'pages/schedule_edit_page.dart';
import 'pages/schedule_list_page.dart';

int _id(GoRouterState state, String name) =>
    int.parse(state.pathParameters[name]!);

/// 앱의 모임 쉘 안에는 목록을, 루트 화면에는 상세·입력을 표시합니다.
List<RouteBase> scheduleShellRoutes({
  required GlobalKey<NavigatorState> rootNavigatorKey,
}) => [
  GoRoute(
    path: '/meetings/:meetingId/schedules',
    builder: (_, state) => ScheduleListPage(meetingId: _id(state, 'meetingId')),
    routes: [
      GoRoute(
        path: 'new',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, state) =>
            ScheduleCreatePage(meetingId: _id(state, 'meetingId')),
      ),
      GoRoute(
        path: ':scheduleId',
        parentNavigatorKey: rootNavigatorKey,
        builder: (_, state) => ScheduleDetailPage(
          meetingId: _id(state, 'meetingId'),
          scheduleId: _id(state, 'scheduleId'),
        ),
        routes: [
          GoRoute(
            path: 'edit',
            parentNavigatorKey: rootNavigatorKey,
            builder: (_, state) => ScheduleEditPage(
              meetingId: _id(state, 'meetingId'),
              scheduleId: _id(state, 'scheduleId'),
            ),
          ),
        ],
      ),
    ],
  ),
];
