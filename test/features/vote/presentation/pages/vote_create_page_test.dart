import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/widgets/moa_app_bar.dart';
import 'package:moamoa/features/vote/presentation/pages/vote_create_page.dart';
import 'package:moamoa/features/vote/presentation/providers/vote_providers.dart';

import '../../fakes/fake_vote_repository.dart';

/// 투표 만들기가 [completer] 가 끝날 때까지 끝나지 않는 저장소입니다.
class _SlowVoteRepository extends FakeVoteRepository {
  final completer = Completer<void>();

  @override
  Future<int> createVote({
    required int meetingId,
    required String title,
    required DateTime voteDeadlineAt,
    required List<DateTime> meetingTimes,
  }) async {
    await completer.future;
    return super.createVote(
      meetingId: meetingId,
      title: title,
      voteDeadlineAt: voteDeadlineAt,
      meetingTimes: meetingTimes,
    );
  }
}

void main() {
  final nextYear = DateTime.now().year + 1;
  late ProviderContainer container;
  late List<Object?> popped;

  /// 목록 화면(`/start`) 위에 투표 만들기 화면을 띄웁니다. 닫히면 돌려받은 값을 [popped] 에 모읍니다.
  Future<void> pumpPage(WidgetTester tester, FakeVoteRepository fake) async {
    popped = [];
    container = ProviderContainer(
      overrides: [voteRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(
          path: '/start',
          builder: (_, _) => const Scaffold(body: Text('목록')),
        ),
        GoRoute(
          path: '/vote/new',
          builder: (_, _) => const VoteCreatePage(meetingId: 1),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    unawaited(router.push<int>('/vote/new').then(popped.add));
    await tester.pumpAndSettle();
  }

  /// 화면 대신 ViewModel 로 모든 항목을 채웁니다. 입력 칸 동작은 VoteCreateView 테스트가 봅니다.
  Future<void> fill(WidgetTester tester) async {
    container.read(voteCreateProvider(1).notifier)
      ..changeTitle('10월 정기 모임')
      ..changeDates([DateTime(nextYear, 10, 13)])
      ..changeDeadline(DateTime(nextYear, 10, 12, 23, 59));
    await tester.pump();
  }

  group(VoteCreatePage, () {
    testWidgets('빈 채로 투표 시작하기를 누르면 투표를 만들지 않고 빈 항목마다 오류 문구를 보여준다', (
      tester,
    ) async {
      final fake = FakeVoteRepository();
      await pumpPage(tester, fake);

      await tester.tap(find.text('투표 시작하기'));
      await tester.pump();

      expect(fake.createCalls, isEmpty);
      expect(find.text('일정 이름을 입력해 주세요'), findsOneWidget);
      expect(find.text('투표 마감을 골라 주세요'), findsOneWidget);
    });

    testWidgets('모두 채워 투표를 만들면 만든 일정 id 를 돌려주며 화면을 닫는다', (tester) async {
      final fake = FakeVoteRepository();
      await pumpPage(tester, fake);
      await fill(tester);

      await tester.tap(find.text('투표 시작하기'));
      await tester.pumpAndSettle();

      expect(fake.createCalls, hasLength(1));
      expect(popped, [21]);
      expect(find.text('목록'), findsOneWidget);
    });

    testWidgets('서버가 거절하면 서버 문구를 안내하고 입력값을 그대로 둔 채 화면에 남는다', (tester) async {
      final fake = FakeVoteRepository()
        ..error = const AppFailure.unprocessable(message: '투표를 만들 수 없는 모임입니다.');
      await pumpPage(tester, fake);
      await fill(tester);

      await tester.tap(find.text('투표 시작하기'));
      await tester.pump();

      expect(find.text('투표를 만들 수 없는 모임입니다.'), findsOneWidget);
      expect(find.byType(VoteCreatePage), findsOneWidget);
      expect(container.read(voteCreateProvider(1)).form.title, '10월 정기 모임');
      expect(popped, isEmpty);
    });

    testWidgets('만드는 중에는 상단 뒤로 버튼이 눌리지 않고 시스템 뒤로가기로도 닫히지 않는다', (tester) async {
      final slow = _SlowVoteRepository();
      await pumpPage(tester, slow);
      await fill(tester);

      await tester.tap(find.text('투표 시작하기'));
      await tester.pump();
      final back = tester.widget<IconButton>(
        find.descendant(
          of: find.byType(MoaAppBar),
          matching: find.byType(IconButton),
        ),
      );
      expect(back.onPressed, isNull);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(VoteCreatePage), findsOneWidget);

      slow.completer.complete();
      await tester.pumpAndSettle();
      expect(popped, [21]);
    });
  });
}
