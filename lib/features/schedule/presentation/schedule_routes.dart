import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/features/attendance/presentation/pages/attendance_manage_page.dart';

import 'pages/schedule_create_page.dart';
import 'pages/schedule_detail_page.dart';
import 'pages/schedule_edit_page.dart';
import 'pages/schedule_list_page.dart';

int _id(GoRouterState state, String name) =>
    int.parse(state.pathParameters[name]!);

/// 앱의 모임 쉘 안에는 목록을, 루트 화면에는 상세·입력을 표시합니다.
List<GoRoute> scheduleShellRoutes({
  required GlobalKey<NavigatorState> rootNavigatorKey,
}) => [
  GoRoute(
    path: '/meetings/:meetingId/schedules',
    builder: (_, state) => ScheduleListPage(meetingId: _id(state, 'meetingId')),
    routes: [
      GoRoute(
        path: 'new',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => MaterialPage<void>(
          key: state.pageKey,
          child: ScheduleCreatePage(meetingId: _id(state, 'meetingId')),
        ),
      ),
      GoRoute(
        path: ':scheduleId',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (_, state) => MaterialPage<void>(
          key: state.pageKey,
          child: ScheduleDetailPage(
            meetingId: _id(state, 'meetingId'),
            scheduleId: _id(state, 'scheduleId'),
          ),
        ),
        routes: [
          GoRoute(
            path: 'attendances',
            parentNavigatorKey: rootNavigatorKey,
            pageBuilder: (_, state) => MaterialPage<void>(
              key: state.pageKey,
              child: AttendanceManagePage(
                meetingId: _id(state, 'meetingId'),
                scheduleId: _id(state, 'scheduleId'),
              ),
            ),
          ),
          GoRoute(
            path: 'edit',
            parentNavigatorKey: rootNavigatorKey,
            pageBuilder: (_, state) => MaterialPage<void>(
              key: state.pageKey,
              child: ScheduleEditPage(
                meetingId: _id(state, 'meetingId'),
                scheduleId: _id(state, 'scheduleId'),
              ),
            ),
          ),
        ],
      ),
    ],
  ),
];
