import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/features/vote/presentation/pages/vote_create_page.dart';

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
      // ':scheduleId' 보다 앞에 두어 'votes' 가 일정 id 로 읽히지 않게 합니다.
      GoRoute(
        path: 'votes/new',
        parentNavigatorKey: rootNavigatorKey,
        // 투표를 만들면 만든 일정 id 를 돌려줍니다.
        pageBuilder: (_, state) => MaterialPage<int>(
          key: state.pageKey,
          child: VoteCreatePage(meetingId: _id(state, 'meetingId')),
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
