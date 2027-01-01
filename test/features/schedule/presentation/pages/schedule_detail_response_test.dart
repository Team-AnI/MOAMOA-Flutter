import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/widgets/moa_profile_avatar.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_detail_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_respondent.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_submit_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_summary.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';
import 'package:moamoa/features/schedule/presentation/pages/schedule_detail_page.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';

import '../../fakes/fake_schedule_repository.dart';
import '../../fakes/fake_schedule_response_repository.dart';

/// 응답 보내기만 거절하는 저장소입니다. 현황 조회는 그대로 됩니다.
class _RejectingRepository extends FakeScheduleResponseRepository {
  _RejectingRepository({required super.responses});

  @override
  Future<void> submitMyResponse(ScheduleResponseSubmitRequest request) async {
    submitCalls.add(request);
    throw const AppFailure.unprocessable(message: '응답 마감이 지났습니다.');
  }
}

/// 처음 조회 뒤의 다시 불러오기를 [refetchGate] 로 붙잡거나 [refetchError] 로 실패시키는 저장소입니다.
class _RefetchControlledRepository extends FakeScheduleResponseRepository {
  _RefetchControlledRepository({required super.responses});

  Completer<void>? refetchGate;
  Object? refetchError;

  @override
  Future<ScheduleResponses> getScheduleResponses(
    ScheduleResponsesRequest request,
  ) async {
    if (listCalls.isNotEmpty) {
      await refetchGate?.future;
      if (refetchError case final error?) {
        listCalls.add(request);
        throw error;
      }
    }
    return super.getScheduleResponses(request);
  }
}

/// 처음 조회 뒤의 일정 상세 다시 불러오기를 [detailGate] 로 붙잡는 저장소입니다.
class _SlowDetailScheduleRepository extends FakeScheduleRepository {
  _SlowDetailScheduleRepository({required super.schedules});

  Completer<void>? detailGate;

  @override
  Future<Schedule> getSchedule(ScheduleDetailRequest request) async {
    if (detailCallCount > 0) await detailGate?.future;
    return super.getSchedule(request);
  }
}

void main() {
  final startAt = DateTime(DateTime.now().year + 1, 10, 20, 19);
  final run = Schedule(id: 20, title: '10월 정기 러닝', startAt: startAt);

  ScheduleRespondent member(int id, String name) => ScheduleRespondent(
    memberId: id,
    userName: name,
    profileColor: ProfileColor.lightBlue,
  );

  /// 8명 중 참석 5·불참 1·미정 1·미응답 1 인 현황입니다.
  final responses = ScheduleResponses(
    summary: const ScheduleResponseSummary(
      attendingCount: 5,
      notAttendingCount: 1,
      undecidedCount: 1,
      noResponseCount: 1,
      totalCount: 8,
    ),
    attendingMembers: [for (var i = 1; i <= 5; i++) member(i, '참석$i')],
    notAttendingMembers: [member(6, '불참')],
    undecidedMembers: [member(7, '미정')],
    noResponseMembers: [member(8, '미응답')],
  );

  late FakeScheduleResponseRepository responseRepository;
  late FakeScheduleRepository scheduleRepository;

  Future<void> pumpDetailPage(
    WidgetTester tester, {
    Schedule? schedule,
    bool isAdmin = false,
    FakeScheduleResponseRepository? fake,
    FakeScheduleRepository? scheduleFake,
  }) async {
    responseRepository =
        fake ?? FakeScheduleResponseRepository(responses: responses);
    scheduleRepository =
        scheduleFake ?? FakeScheduleRepository(schedules: [schedule ?? run]);
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(
          path: '/detail',
          builder: (_, _) =>
              const ScheduleDetailPage(meetingId: 1, scheduleId: 20),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          scheduleRepositoryProvider.overrideWithValue(scheduleRepository),
          scheduleResponseRepositoryProvider.overrideWithValue(
            responseRepository,
          ),
          groupMyRoleProvider.overrideWith(
            (ref, groupId) async =>
                isAdmin ? MemberRole.admin : MemberRole.member,
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/detail');
    await tester.pumpAndSettle();
  }

  FilledButton respondButton(WidgetTester tester, String label) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, label));

  group('ScheduleDetailPage 참석 응답', () {
    testWidgets('구성원에게 응답별 인원과 참석할게요 버튼을 보여주고 참석자 프로필은 보여주지 않는다', (
      tester,
    ) async {
      await pumpDetailPage(tester);

      expect(find.text('참석 응답'), findsOneWidget);
      expect(find.text('7/8명 응답'), findsOneWidget);
      expect(find.byType(MoaProfileAvatar), findsNothing);
      expect(respondButton(tester, '참석할게요').onPressed, isNotNull);
    });

    testWidgets('관리자에게는 참석자 프로필을 겹쳐 보여준다', (tester) async {
      await pumpDetailPage(tester, isAdmin: true);

      expect(find.byType(MoaProfileAvatar), findsNWidgets(5));
    });

    testWidgets('응답 시트에서 아직 모르겠어요를 골라 보내면 미정으로 저장하고 현황을 다시 불러온다', (
      tester,
    ) async {
      await pumpDetailPage(tester);

      await tester.tap(find.text('참석할게요'));
      await tester.pumpAndSettle();
      expect(find.text('10월 정기 러닝에 참석하나요?'), findsOneWidget);
      await tester.tap(find.text('아직 모르겠어요'));
      await tester.pump();
      await tester.tap(find.text('응답 보내기'));
      await tester.pumpAndSettle();

      expect(
        responseRepository.submitCalls.single.status,
        ScheduleResponseStatus.undecided,
      );
      expect(responseRepository.listCalls, hasLength(2));
    });

    testWidgets('응답을 보낸 뒤 현황을 다시 불러오는 동안에는 버튼을 막아 같은 응답을 두 번 보내지 않는다', (
      tester,
    ) async {
      final fake = _RefetchControlledRepository(responses: responses)
        ..refetchGate = Completer<void>();
      await pumpDetailPage(tester, fake: fake);

      await tester.tap(find.text('참석할게요'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('아직 모르겠어요'));
      await tester.pump();
      await tester.tap(find.text('응답 보내기'));
      await tester.pumpAndSettle();

      expect(fake.submitCalls, hasLength(1));
      expect(respondButton(tester, '참석할게요').onPressed, isNull);

      fake.refetchGate!.complete();
      await tester.pumpAndSettle();
      expect(respondButton(tester, '참석할게요').onPressed, isNotNull);
    });

    testWidgets('이미 응답했으면 버튼에 응답 바꾸기와 내 응답을 보여준다', (tester) async {
      await pumpDetailPage(
        tester,
        fake: FakeScheduleResponseRepository(
          responses: responses.copyWith(
            myStatus: ScheduleResponseStatus.attending,
          ),
        ),
      );

      expect(find.text('응답 바꾸기 · 참석'), findsOneWidget);
    });

    testWidgets('응답 마감이 지났으면 버튼을 막고 이유를 보여준다', (tester) async {
      await pumpDetailPage(
        tester,
        fake: FakeScheduleResponseRepository(
          responses: responses.copyWith(
            responseDeadlineAt: DateTime.now().subtract(
              const Duration(minutes: 1),
            ),
          ),
        ),
      );

      expect(find.text('응답 마감이 지났어요'), findsOneWidget);
      expect(respondButton(tester, '참석할게요').onPressed, isNull);
    });

    testWidgets('투표 중인 일정에는 참석 응답 영역과 버튼이 없다', (tester) async {
      await pumpDetailPage(
        tester,
        schedule: run.copyWith(status: ScheduleStatus.voting),
      );

      expect(find.text('참석 응답'), findsNothing);
      expect(find.widgetWithText(FilledButton, '참석할게요'), findsNothing);
    });

    testWidgets('참석 현황을 불러오지 못하면 안내를 보여주고 다시 시도하면 인원을 보여준다', (tester) async {
      final fake = FakeScheduleResponseRepository(responses: responses)
        ..error = Exception('network');
      await pumpDetailPage(tester, fake: fake);
      expect(find.text('참석 현황을 불러오지 못했어요'), findsOneWidget);
      expect(respondButton(tester, '참석할게요').onPressed, isNull);

      fake.error = null;
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();

      expect(find.text('7/8명 응답'), findsOneWidget);
    });

    testWidgets('응답은 저장됐는데 현황을 다시 불러오지 못하면 지난 인원 대신 안내와 다시 시도를 보여준다', (
      tester,
    ) async {
      final fake = _RefetchControlledRepository(responses: responses)
        ..refetchError = Exception('network');
      await pumpDetailPage(tester, fake: fake);
      expect(find.text('7/8명 응답'), findsOneWidget);

      await tester.tap(find.text('참석할게요'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('아직 모르겠어요'));
      await tester.pump();
      await tester.tap(find.text('응답 보내기'));
      await tester.pumpAndSettle();

      expect(find.text('참석 현황을 불러오지 못했어요'), findsOneWidget);
      expect(find.text('7/8명 응답'), findsNothing);
      expect(respondButton(tester, '참석할게요').onPressed, isNull);

      fake
        ..refetchError = null
        ..responses = responses.copyWith(
          myStatus: ScheduleResponseStatus.undecided,
        );
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();

      expect(find.text('7/8명 응답'), findsOneWidget);
      expect(find.text('응답 바꾸기 · 미정'), findsOneWidget);
    });

    testWidgets('보는 사이 일정이 취소돼 응답이 거절되면 일정도 다시 불러와 버튼을 막고 취소 이유를 보여준다', (
      tester,
    ) async {
      await pumpDetailPage(
        tester,
        fake: _RejectingRepository(responses: responses),
      );
      expect(scheduleRepository.detailCallCount, 1);
      // 서버에서는 그사이 일정이 취소됨
      scheduleRepository.schedules = [
        run.copyWith(status: ScheduleStatus.canceled),
      ];

      await tester.tap(find.text('참석할게요'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('참석할게요').last);
      await tester.pump();
      await tester.tap(find.text('응답 보내기'));
      await tester.pumpAndSettle();

      expect(scheduleRepository.detailCallCount, 2);
      expect(find.text('취소된 일정이라 응답할 수 없어요'), findsOneWidget);
      expect(respondButton(tester, '참석할게요').onPressed, isNull);
    });

    testWidgets('응답이 거절된 뒤 일정 상세를 다시 불러오는 동안에는 참석 현황이 먼저 와도 버튼을 막는다', (
      tester,
    ) async {
      final scheduleFake = _SlowDetailScheduleRepository(schedules: [run])
        ..detailGate = Completer<void>();
      await pumpDetailPage(
        tester,
        fake: _RejectingRepository(responses: responses),
        scheduleFake: scheduleFake,
      );
      scheduleFake.schedules = [run.copyWith(status: ScheduleStatus.canceled)];

      await tester.tap(find.text('참석할게요'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('참석할게요').last);
      await tester.pump();
      await tester.tap(find.text('응답 보내기'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5)); // 하단 안내가 사라질 때까지

      expect(respondButton(tester, '참석할게요').onPressed, isNull);

      scheduleFake.detailGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('취소된 일정이라 응답할 수 없어요'), findsOneWidget);
      expect(respondButton(tester, '참석할게요').onPressed, isNull);
    });

    testWidgets('응답을 보내다 거절되면 서버 문구를 하단 안내로 보여준다', (tester) async {
      await pumpDetailPage(
        tester,
        fake: _RejectingRepository(responses: responses),
      );

      await tester.tap(find.text('참석할게요'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('참석할게요').last);
      await tester.pump();
      await tester.tap(find.text('응답 보내기'));
      await tester.pumpAndSettle();

      expect(find.text('응답 마감이 지났습니다.'), findsOneWidget);
    });
  });
}
