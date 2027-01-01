import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/core/widgets/moa_app_bar.dart';
import 'package:moamoa/features/vote/domain/entities/vote.dart';
import 'package:moamoa/features/vote/domain/entities/vote_candidate.dart';
import 'package:moamoa/features/vote/domain/entities/vote_member_response.dart';
import 'package:moamoa/features/vote/domain/entities/vote_responses.dart';
import 'package:moamoa/features/vote/domain/entities/vote_status.dart';
import 'package:moamoa/features/vote/presentation/widgets/vote_candidate_table.dart';
import 'package:moamoa/features/vote/presentation/widgets/vote_confirm_sheet.dart';
import 'package:moamoa/features/vote/presentation/widgets/vote_result_view.dart';

import '../../fakes/vote_fixtures.dart';

/// 화면을 쓰는 쪽 대신 콜백으로 받은 값을 기록합니다.
class _Calls {
  final confirmed = <DateTime>[];
  final saved = <List<DateTime>>[];
  var retries = 0;
}

void main() {
  late _Calls calls;

  setUp(() => calls = _Calls());

  /// 목록 화면(`/start`) 위에 결과 화면을 띄웁니다. 화면이 닫히면 목록 문구가 보입니다.
  Future<void> pumpView(
    WidgetTester tester, {
    Vote? vote,
    bool isAdmin = true,
    AsyncValue<VoteResponses>? responses,
    bool saving = false,
    bool confirming = false,
  }) async {
    // 시안과 같은 393 x 852 화면에 띄웁니다.
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(
          path: '/start',
          builder: (_, _) => const Scaffold(body: Text('목록')),
        ),
        GoRoute(
          path: '/vote',
          builder: (_, _) => VoteResultView(
            vote: vote ?? sampleVote(),
            isAdmin: isAdmin,
            responses: isAdmin
                ? responses ?? AsyncValue.data(sampleResponses())
                : null,
            saving: saving,
            confirming: confirming,
            onRetryResponses: () => calls.retries++,
            onSave: calls.saved.add,
            onConfirm: calls.confirmed.add,
          ),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.push('/vote');
    await tester.pumpAndSettle();
  }

  group(VoteResultView, () {
    testWidgets('투표 중인 투표를 받으면 마감 알약·제목·안내 문구와 후보 표를 보여준다', (tester) async {
      await pumpView(tester);

      expect(find.text('투표 중 · 9월 20일 마감'), findsOneWidget);
      expect(find.text('10월 정기 모임'), findsOneWidget);
      expect(find.text('가능한 시간을 모두 눌러 주세요.'), findsOneWidget);
      expect(find.textContaining('10/13'), findsOneWidget);
      expect(find.textContaining('10/14'), findsOneWidget);
      expect(find.text('18:00'), findsOneWidget);
      expect(find.text('19:00'), findsOneWidget);
      for (final count in ['2', '5', '0', '7']) {
        expect(
          find.descendant(
            of: find.byType(VoteCandidateTable),
            matching: find.text(count),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('서버에 저장된 내 선택 칸 하나만 선택된 칸으로 표시한다', (tester) async {
      await pumpView(tester);

      final selected = tester
          .widgetList<Semantics>(
            find.descendant(
              of: find.byType(VoteCandidateTable),
              matching: find.byType(Semantics),
            ),
          )
          .where((s) => s.properties.selected == true);
      expect(selected, hasLength(1));
    });

    testWidgets('관리자에게는 응답·미응답 수와 미응답 이름, 일정 확정하기 버튼을 보여준다', (tester) async {
      await pumpView(tester);

      expect(find.text('7/8명'), findsOneWidget);
      expect(find.text('응답'), findsOneWidget);
      expect(find.text('미응답'), findsOneWidget);
      expect(find.text('미응답 이름 미설정'), findsOneWidget);
      expect(find.text('일정 확정하기'), findsOneWidget);
    });

    testWidgets('구성원에게는 응답 인원만 보여주고 확정 버튼을 보여주지 않는다', (tester) async {
      await pumpView(tester, isAdmin: false);

      expect(find.text('응답 7/8명'), findsOneWidget);
      expect(find.text('미응답'), findsNothing);
      expect(find.textContaining('미응답 이름'), findsNothing);
      expect(find.text('일정 확정하기'), findsNothing);
    });

    testWidgets('마감된 투표를 구성원이 보면 확정을 기다린다는 안내를 보여준다', (tester) async {
      await pumpView(
        tester,
        vote: sampleVote(votingOpen: false),
        isAdmin: false,
      );

      expect(find.text('투표 마감'), findsOneWidget);
      expect(find.text('투표가 끝났어요.'), findsOneWidget);
      expect(find.text('투표가 마감됐어요. 관리자가 일정을 확정하면 알려 드릴게요.'), findsOneWidget);
    });

    testWidgets('마감된 투표를 관리자가 보면 확정 전 알약과 확정 버튼을 보여준다', (tester) async {
      await pumpView(tester, vote: sampleVote(votingOpen: false));

      expect(find.text('투표 마감 · 확정 전'), findsOneWidget);
      expect(find.text('투표가 끝났어요. 일정을 확정해 주세요.'), findsOneWidget);
      expect(find.text('일정 확정하기'), findsOneWidget);
    });

    for (final status in [VoteStatus.confirmed, VoteStatus.canceled]) {
      testWidgets('${status.name} 투표는 관리자에게도 확정 버튼을 보여주지 않는다', (tester) async {
        await pumpView(
          tester,
          vote: sampleVote(status: status, votingOpen: false),
        );

        expect(find.text('일정 확정하기'), findsNothing);
      });
    }

    testWidgets(
      '응답 현황을 다시 불러와 모두 응답했으면 투표의 응답 수가 아니라 응답 현황의 숫자로 8/8명·미응답 0을 보여준다',
      (tester) async {
        await pumpView(
          tester,
          responses: AsyncValue.data(
            VoteResponses(
              memberCount: 8,
              respondedCount: 8,
              members: [
                for (var id = 1; id <= 8; id++)
                  VoteMemberResponse(memberId: id, responded: true),
              ],
            ),
          ),
        );

        expect(find.text('8/8명'), findsOneWidget);
        expect(find.text('7/8명'), findsNothing);
        final unresponded = find
            .ancestor(of: find.text('미응답'), matching: find.byType(Column))
            .first;
        expect(
          find.descendant(of: unresponded, matching: find.text('0')),
          findsOneWidget,
        );
        expect(find.textContaining('미응답 '), findsNothing);
      },
    );

    testWidgets(
      '응답 현황을 한 번 불러온 뒤 다시 조회에 실패하면 이전 응답 현황이 아니라 투표의 숫자 7/8명·미응답 1로 돌아간다',
      (tester) async {
        var fail = false;
        final responsesProvider = FutureProvider<VoteResponses>((ref) async {
          if (fail) throw Exception('network');
          return VoteResponses(
            memberCount: 8,
            respondedCount: 6,
            members: [
              for (var id = 1; id <= 6; id++)
                VoteMemberResponse(memberId: id, responded: true),
              const VoteMemberResponse(memberId: 7, responded: false),
              const VoteMemberResponse(memberId: 8, responded: false),
            ],
          );
        });
        final container = ProviderContainer(retry: (_, _) => null);
        addTearDown(container.dispose);
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Consumer(
                builder: (_, ref, _) => VoteResultView(
                  vote: sampleVote(),
                  isAdmin: true,
                  responses: ref.watch(responsesProvider),
                  saving: false,
                  confirming: false,
                  onRetryResponses: () => ref.invalidate(responsesProvider),
                  onSave: calls.saved.add,
                  onConfirm: calls.confirmed.add,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('6/8명'), findsOneWidget);

        fail = true;
        container.invalidate(responsesProvider);
        await tester.pumpAndSettle();

        expect(find.text('미응답 이름을 불러오지 못했어요'), findsOneWidget);
        expect(find.text('7/8명'), findsOneWidget);
        expect(find.text('6/8명'), findsNothing);
        final unresponded = find
            .ancestor(of: find.text('미응답'), matching: find.byType(Column))
            .first;
        expect(
          find.descendant(of: unresponded, matching: find.text('1')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '응답 현황 조회가 실패하면 실패 문구를 보여주고 다시 시도를 누르면 onRetryResponses 를 부른다',
      (tester) async {
        await pumpView(
          tester,
          responses: AsyncValue.error(Exception('network'), StackTrace.empty),
        );

        expect(find.text('미응답 이름을 불러오지 못했어요'), findsOneWidget);
        expect(find.text('7/8명'), findsOneWidget);
        await tester.tap(find.text('다시 시도'));
        expect(calls.retries, 1);
      },
    );

    testWidgets('응답 현황을 불러오는 중이면 불러오는 중 문구를 보여준다', (tester) async {
      await pumpView(tester, responses: const AsyncValue.loading());

      expect(find.text('미응답 이름을 불러오는 중이에요'), findsOneWidget);
    });

    testWidgets('모두 응답했으면 미응답 이름 줄을 보여주지 않는다', (tester) async {
      await pumpView(
        tester,
        responses: const AsyncValue.data(
          VoteResponses(
            memberCount: 1,
            respondedCount: 1,
            members: [VoteMemberResponse(memberId: 1, responded: true)],
          ),
        ),
      );

      expect(find.textContaining('미응답 이름'), findsNothing);
      expect(find.textContaining('미응답 '), findsNothing);
    });

    testWidgets('확정 시트에서 맨 위 후보 그대로 확정하면 가능 인원이 가장 많은 시간으로 onConfirm 을 부른다', (
      tester,
    ) async {
      await pumpView(tester);

      await tester.tap(find.text('일정 확정하기'));
      await tester.pumpAndSettle();
      expect(find.text('어느 시간으로 확정할까요?'), findsOneWidget);
      expect(find.text('7명 가능 · 가장 많음'), findsOneWidget);
      await tester.tap(find.text('이 시간으로 확정'));
      await tester.pumpAndSettle();

      expect(calls.confirmed, [DateTime(voteYear, 10, 14, 19)]);
      expect(find.byType(VoteConfirmSheet), findsNothing);
    });

    testWidgets('확정 시트에서 다른 후보를 고르고 확정하면 고른 시간으로 onConfirm 을 부른다', (
      tester,
    ) async {
      await pumpView(tester);

      await tester.tap(find.text('일정 확정하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('5명 가능'));
      await tester.pump();
      await tester.tap(find.text('이 시간으로 확정'));
      await tester.pumpAndSettle();

      expect(calls.confirmed, [DateTime(voteYear, 10, 13, 19)]);
    });

    testWidgets('확정 시트를 그냥 닫으면 onConfirm 을 부르지 않는다', (tester) async {
      await pumpView(tester);

      await tester.tap(find.text('일정 확정하기'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 40));
      await tester.pumpAndSettle();

      expect(find.byType(VoteConfirmSheet), findsNothing);
      expect(calls.confirmed, isEmpty);
    });

    testWidgets('확정 중이면 저장·확정 버튼과 뒤로 버튼이 눌리지 않고 시스템 뒤로가기로도 닫히지 않는다', (
      tester,
    ) async {
      await pumpView(tester, confirming: true);

      for (final label in ['내 시간 저장', '일정 확정하기']) {
        final button = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, label),
        );
        expect(button.onPressed, isNull);
      }
      final back = tester.widget<IconButton>(
        find.descendant(
          of: find.byType(MoaAppBar),
          matching: find.byType(IconButton),
        ),
      );
      expect(back.onPressed, isNull);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(VoteResultView), findsOneWidget);
    });

    testWidgets('날짜가 3개를 넘으면 칸 영역을 옆으로 넘기고 날짜 머리줄이 따라온다', (tester) async {
      final vote = sampleVote().copyWith(
        candidates: [
          for (var day = 1; day <= 6; day++)
            VoteCandidate(
              meetingTime: DateTime(voteYear, 10, day, 19),
              availableCount: day,
              selectedByMe: false,
            ),
        ],
      );
      await pumpView(tester, vote: vote);
      expect(find.text('날짜는 옆으로, 시간은 위아래로 넘겨 보세요.'), findsOneWidget);
      final firstHeader = find.textContaining('10/1 ');
      final before = tester.getTopLeft(firstHeader).dx;

      await tester.drag(
        find.byKey(const Key('vote-grid')),
        const Offset(-120, 0),
      );
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(firstHeader).dx, lessThan(before));
    });
  });

  group('VoteResultView 내 가능 시간', () {
    /// 표에서 가능 인원 [count] 가 적힌 칸입니다. 예시 투표에서 칸마다 숫자가 다릅니다.
    Finder cell(String count) => find.descendant(
      of: find.byType(VoteCandidateTable),
      matching: find.text(count),
    );

    /// 테두리로 표시된(선택된) 칸 수
    /// 표 안의 칸만 셉니다. 표 밖 Semantics 가 선택 상태를 가져도 섞이지 않습니다.
    int selectedCount(WidgetTester tester) => tester
        .widgetList<Semantics>(
          find.descendant(
            of: find.byType(VoteCandidateTable),
            matching: find.byType(Semantics),
          ),
        )
        .where((s) => s.properties.selected == true)
        .length;

    testWidgets('투표 중에 칸을 누르면 선택이 더해지고 다시 누르면 빠진다', (tester) async {
      await pumpView(tester);
      expect(selectedCount(tester), 1);

      await tester.tap(cell('7'));
      await tester.pump();
      expect(selectedCount(tester), 2);

      await tester.tap(cell('7'));
      await tester.pump();
      expect(selectedCount(tester), 1);
    });

    testWidgets('칸을 고르고 내 시간 저장을 누르면 고른 순서와 관계없이 후보 순서대로 onSave 를 부른다', (
      tester,
    ) async {
      await pumpView(tester, isAdmin: false);

      await tester.tap(cell('7')); // 10/14 19:00
      await tester.tap(cell('2')); // 10/13 18:00
      await tester.pump();
      await tester.tap(find.text('내 시간 저장'));
      await tester.pumpAndSettle();

      expect(calls.saved, [
        [
          DateTime(voteYear, 10, 13, 18),
          DateTime(voteYear, 10, 13, 19),
          DateTime(voteYear, 10, 14, 19),
        ],
      ]);
    });

    testWidgets(
      '하나도 고르지 않고 저장하면 가능한 시간 없음 팝업을 띄우고 보내기를 누르면 빈 목록으로 onSave 를 부른다',
      (tester) async {
        await pumpView(tester, isAdmin: false);
        await tester.tap(cell('5')); // 저장된 내 선택을 뺌
        await tester.pump();

        await tester.tap(find.text('내 시간 저장'));
        await tester.pumpAndSettle();
        expect(find.text('가능한 시간이 없다고 보낼까요?'), findsOneWidget);
        await tester.tap(find.text('보내기'));
        await tester.pumpAndSettle();

        expect(calls.saved, [<DateTime>[]]);
      },
    );

    testWidgets('가능한 시간 없음 팝업에서 취소하면 onSave 를 부르지 않고 선택도 그대로 둔다', (
      tester,
    ) async {
      await pumpView(tester, isAdmin: false);
      await tester.tap(cell('5'));
      await tester.pump();

      await tester.tap(find.text('내 시간 저장'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();

      expect(find.text('가능한 시간이 없다고 보낼까요?'), findsNothing);
      expect(calls.saved, isEmpty);
      expect(selectedCount(tester), 0);
    });

    testWidgets('가능한 시간 없음 팝업을 띄운 사이 같은 투표가 마감되면 보내기를 눌러도 onSave 를 부르지 않는다', (
      tester,
    ) async {
      final vote = ValueNotifier(sampleVote());
      addTearDown(vote.dispose);
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: ValueListenableBuilder<Vote>(
            valueListenable: vote,
            builder: (_, value, _) => VoteResultView(
              vote: value,
              isAdmin: false,
              responses: null,
              saving: false,
              confirming: false,
              onRetryResponses: () {},
              onSave: calls.saved.add,
              onConfirm: calls.confirmed.add,
            ),
          ),
        ),
      );
      await tester.tap(cell('5')); // 저장된 내 선택을 뺌
      await tester.pump();
      await tester.tap(find.text('내 시간 저장'));
      await tester.pumpAndSettle();
      expect(find.text('가능한 시간이 없다고 보낼까요?'), findsOneWidget);

      vote.value = sampleVote(votingOpen: false);
      await tester.pump();
      await tester.tap(find.text('보내기'));
      await tester.pumpAndSettle();

      expect(calls.saved, isEmpty);
    });

    testWidgets('투표 중이면 구성원에게는 내 시간 저장만, 관리자에게는 내 시간 저장과 일정 확정하기를 함께 보여준다', (
      tester,
    ) async {
      await pumpView(tester, isAdmin: false);
      expect(find.text('내 시간 저장'), findsOneWidget);
      expect(find.text('일정 확정하기'), findsNothing);

      await pumpView(tester);
      expect(find.text('내 시간 저장'), findsOneWidget);
      expect(find.text('일정 확정하기'), findsOneWidget);
    });

    testWidgets('마감된 투표는 칸을 눌러도 선택이 바뀌지 않고 내 시간 저장 버튼이 없다', (tester) async {
      await pumpView(tester, vote: sampleVote(votingOpen: false));

      await tester.tap(cell('7'));
      await tester.pump();

      expect(selectedCount(tester), 1);
      expect(find.text('내 시간 저장'), findsNothing);
    });

    testWidgets('저장 중이면 칸을 눌러도 선택이 바뀌지 않고 저장·확정 버튼이 눌리지 않는다', (tester) async {
      await pumpView(tester, saving: true);

      await tester.tap(cell('7'));
      await tester.pump();

      expect(selectedCount(tester), 1);
      for (final label in ['내 시간 저장', '일정 확정하기']) {
        final button = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, label),
        );
        expect(button.onPressed, isNull);
      }
    });
  });
}
