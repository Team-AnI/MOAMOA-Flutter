import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_list_request.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_member.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_status.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_update_request.dart';
import 'package:moamoa/features/attendance/presentation/pages/attendance_manage_page.dart';
import 'package:moamoa/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';

import '../../../schedule/fakes/fake_schedule_repository.dart';
import '../../fakes/applying_attendance_repository.dart';
import '../../fakes/fake_attendance_repository.dart';

/// 저장만 거절하는 저장소입니다. 현황 조회는 그대로 됩니다.
class _RejectingRepository extends FakeAttendanceRepository {
  @override
  Future<void> updateAttendances(AttendanceUpdateRequest request) async {
    throw const AppFailure.unprocessable(message: '취소된 일정입니다.');
  }
}

/// 저장 뒤 다시 불러오기를 [refetchGate] 가 끝날 때까지 붙잡는 저장소입니다. [rejectUpdate] 면 저장을 거절합니다.
class _SlowRefetchRepository extends FakeAttendanceRepository {
  _SlowRefetchRepository({required this.rejectUpdate});

  final bool rejectUpdate;
  final refetchGate = Completer<void>();

  @override
  Future<List<AttendanceMember>> getAttendances(
    AttendanceListRequest request,
  ) async {
    if (listCalls.isNotEmpty) await refetchGate.future;
    return super.getAttendances(request);
  }

  @override
  Future<void> updateAttendances(AttendanceUpdateRequest request) async {
    if (rejectUpdate) {
      throw const AppFailure.unprocessable(message: '취소된 일정입니다.');
    }
    return super.updateAttendances(request);
  }
}

/// 저장은 현황에 반영하고(서버 대신), 처음 조회 뒤의 다시 불러오기는 [refetchGate] 로 붙잡거나 [refetchError] 로 실패시키는 저장소입니다.
class _ControlledRefetchRepository extends ApplyingAttendanceRepository {
  Completer<void>? refetchGate;
  Object? refetchError;

  @override
  Future<List<AttendanceMember>> getAttendances(
    AttendanceListRequest request,
  ) async {
    if (listCalls.isNotEmpty) {
      await refetchGate?.future;
      if (refetchError case final error?) {
        listCalls.add(request);
        throw error;
      }
    }
    return super.getAttendances(request);
  }
}

void main() {
  final startAt = DateTime(DateTime.now().year + 1, 9, 9, 19);
  final schedule = Schedule(id: 20, title: '스터디 회식', startAt: startAt);
  const members = [
    AttendanceMember(
      memberId: 3,
      userName: '김모아',
      profileColor: ProfileColor.lightBlue,
      status: AttendanceStatus.present,
    ),
    AttendanceMember(
      memberId: 9,
      userName: '최모아',
      profileColor: ProfileColor.blue,
    ),
  ];

  Future<void> pumpPage(
    WidgetTester tester,
    FakeAttendanceRepository attendanceRepository,
  ) async {
    attendanceRepository.attendances = members;
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      initialLocation: '/attendances',
      routes: [
        GoRoute(
          path: '/attendances',
          builder: (_, _) =>
              const AttendanceManagePage(meetingId: 1, scheduleId: 20),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          scheduleRepositoryProvider.overrideWithValue(
            FakeScheduleRepository(schedules: [schedule]),
          ),
          attendanceRepositoryProvider.overrideWithValue(attendanceRepository),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// 인원 칸과 구성원 줄에 같은 상태 이름이 있어, 맨 아래 구성원(최모아)의 칩을 고릅니다.
  Finder lastChip(String label) => find.text(label).last;

  group(AttendanceManagePage, () {
    testWidgets('일정 이름·날짜와 상태별 인원, 구성원별 출석을 보여준다', (tester) async {
      await pumpPage(tester, FakeAttendanceRepository());

      expect(find.text('출석 관리'), findsOneWidget);
      expect(find.textContaining('스터디 회식'), findsOneWidget);
      expect(find.textContaining('9월 9일'), findsOneWidget);
      expect(find.text('김모아'), findsOneWidget);
      expect(find.text('최모아'), findsOneWidget);
      expect(find.text('미체크'), findsOneWidget);
    });

    testWidgets('미체크 구성원의 지각 칩을 누르면 그 구성원만 저장하고 다시 불러온 현황을 보여준다', (
      tester,
    ) async {
      final fake = ApplyingAttendanceRepository();
      await pumpPage(tester, fake);

      await tester.tap(lastChip('지각'));
      await tester.pumpAndSettle();

      expect(fake.updateCalls.single.statuses, {9: AttendanceStatus.late});
      expect(fake.listCalls, hasLength(2));
      expect(fake.attendances.last.status, AttendanceStatus.late);
    });

    testWidgets('저장이 거절되면 서버 문구를 하단 안내로 보여준다', (tester) async {
      await pumpPage(tester, _RejectingRepository());

      await tester.tap(lastChip('결석'));
      await tester.pumpAndSettle();

      expect(find.text('취소된 일정입니다.'), findsOneWidget);
    });

    for (final (label, reject) in [('저장되면', false), ('저장이 거절되면', true)]) {
      testWidgets('칩을 눌러 $label 다시 불러오는 동안에도 로딩 화면 없이 구성원 목록을 그대로 보여준다', (
        tester,
      ) async {
        final fake = _SlowRefetchRepository(rejectUpdate: reject);
        await pumpPage(tester, fake);

        await tester.tap(lastChip('지각'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(find.text('김모아'), findsOneWidget);
        expect(find.text('취소된 일정입니다.'), reject ? findsOneWidget : findsNothing);

        fake.refetchGate.complete();
        await tester.pumpAndSettle();
      });
    }

    testWidgets('저장은 됐는데 출석 현황을 다시 불러오지 못하면 지난 목록 대신 안내와 다시 시도를 보여준다', (
      tester,
    ) async {
      final fake = _ControlledRefetchRepository()
        ..refetchError = Exception('network');
      await pumpPage(tester, fake);

      await tester.tap(lastChip('지각'));
      await tester.pumpAndSettle();

      expect(fake.updateCalls.single.statuses, {9: AttendanceStatus.late});
      expect(find.text('출석 정보를 불러오지 못했어요'), findsOneWidget);
      expect(find.text('최모아'), findsNothing);

      fake.refetchError = null;
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();

      expect(find.text('최모아'), findsOneWidget);
      expect(find.text('출석 정보를 불러오지 못했어요'), findsNothing);
    });

    testWidgets('저장 뒤 출석 현황을 다시 불러오는 동안 칩을 또 눌러도 한 번만 저장한다', (tester) async {
      final fake = _ControlledRefetchRepository()
        ..refetchGate = Completer<void>();
      await pumpPage(tester, fake);

      await tester.tap(lastChip('지각'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(lastChip('지각'));
      await tester.pump();

      expect(fake.updateCalls, hasLength(1));

      fake.refetchGate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('일정을 불러오지 못해도 출석 정보 안내를 보여준다', (tester) async {
      final fake = FakeAttendanceRepository()..attendances = members;
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            scheduleRepositoryProvider.overrideWithValue(
              FakeScheduleRepository(schedules: [schedule])
                ..error = Exception('network'),
            ),
            attendanceRepositoryProvider.overrideWithValue(fake),
          ],
          child: const MaterialApp(
            home: AttendanceManagePage(meetingId: 1, scheduleId: 20),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('출석 정보를 불러오지 못했어요'), findsOneWidget);
    });

    testWidgets('출석 현황을 불러오지 못하면 안내를 보여주고 다시 시도하면 구성원을 보여준다', (tester) async {
      final fake = FakeAttendanceRepository()..error = Exception('network');
      await pumpPage(tester, fake);
      expect(find.text('출석 정보를 불러오지 못했어요'), findsOneWidget);

      fake.error = null;
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();

      expect(find.text('김모아'), findsOneWidget);
    });
  });
}
