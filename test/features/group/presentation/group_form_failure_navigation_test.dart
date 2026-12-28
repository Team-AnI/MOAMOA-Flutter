import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/app/app.dart';
import 'package:moamoa/core/network/auth_session.dart';
import 'package:moamoa/features/auth/presentation/providers/auth_providers.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/domain/repositories/group_repository.dart';
import 'package:moamoa/features/group/presentation/pages/group_form_page.dart';
import 'package:moamoa/features/group/presentation/pages/group_list_page.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/group/presentation/widgets/group_list_section.dart';

import '../fake_group_repository.dart';

Future<State<GroupListPage>> _openGroups(
  WidgetTester tester,
  FakeGroupRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        initialAuthStatusProvider.overrideWithValue(
          AuthSessionStatus.authenticated,
        ),
        groupRepositoryProvider.overrideWithValue(repository),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('내 모임'));
  await tester.pumpAndSettle();
  return tester.state(find.byType(GroupListPage));
}

Future<void> _openForm(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('모임 추가'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Finder get _groupCard => find.descendant(
  of: find.byType(GroupListSection),
  matching: find.text('모임'),
);

void main() {
  group(GroupFormPage, () {
    testWidgets('가입 오류 안내 중 다른 요청이 시작되면 중복 제출을 막고 안내를 유지한다', (tester) async {
      final repository = FakeGroupRepository()
        ..groups = [makeGroup(MemberRole.member)]
        ..joinFailure = const GroupFailure(GroupFailureReason.notFound);
      await _openGroups(tester, repository);
      await _openForm(tester, '초대 코드로 가입');
      await tester.enterText(find.byType(TextFormField), 'WRONG');
      await tester.tap(find.text('가입하기'));
      await tester.pumpAndSettle();
      expect(find.text('유효하지 않은 초대 코드입니다.'), findsOneWidget);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(GroupFormPage)),
        listen: false,
      );
      final pending = container
          .read(groupProvider.notifier)
          .create(name: '새 모임', description: '소개');
      // 버튼이 비활성으로 다시 그려지기 전에 탭합니다.
      repository.joinFailure = null;
      await tester.tap(find.text('가입하기'));
      await tester.pump();
      expect(find.text('유효하지 않은 초대 코드입니다.'), findsOneWidget);
      repository.pendingCreate.complete(makeGroup(MemberRole.admin));
      await pending;
      await tester.pumpAndSettle();
      expect(find.text('유효하지 않은 초대 코드입니다.'), findsOneWidget);
    });

    for (final retryFails in [false, true]) {
      testWidgets(
        retryFails
            ? '가입 후 목록 재조회가 실패하면 재시도 안내를 유지한다'
            : '가입 후 목록 재조회가 성공하면 이전 오류를 해제한다',
        (tester) async {
          final repository = FakeGroupRepository()
            ..loadFailure = const GroupFailure(GroupFailureReason.unavailable);
          await _openGroups(tester, repository);
          expect(find.text('다시 시도'), findsOneWidget);
          await tester.tap(find.text('초대 코드로 가입'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextFormField), 'CODE');
          await tester.tap(find.text('가입하기'));
          await tester.pumpAndSettle();
          if (!retryFails) {
            repository.loadFailure = null;
            repository.groups = [makeGroup(MemberRole.member)];
          }
          await tester.tap(find.text('내 모임으로'));
          await tester.pumpAndSettle();
          expect(find.byType(GroupListPage), findsOneWidget);
          expect(
            find.text('다시 시도'),
            retryFails ? findsOneWidget : findsNothing,
          );
          expect(_groupCard, findsOneWidget);
        },
      );
    }

    for (final submit in [false, true]) {
      testWidgets(
        '목록 조회 실패 후 가입 화면에서 ${submit ? '가입 실패 뒤' : '제출 없이'} 복귀하면 목록 오류와 재시도를 유지한다',
        (tester) async {
          final repository = FakeGroupRepository()
            ..groups = [makeGroup(MemberRole.member)]
            ..loadFailure = const GroupFailure(GroupFailureReason.unavailable)
            ..joinFailure = const GroupFailure(GroupFailureReason.notFound);
          await _openGroups(tester, repository);
          expect(find.text('다시 시도'), findsOneWidget);
          expect(find.text('아직 참여한 모임이 없어요'), findsNothing);
          await tester.tap(find.text('초대 코드로 가입'));
          await tester.pumpAndSettle();
          if (submit) {
            await tester.enterText(find.byType(TextFormField), 'WRONG');
            await tester.tap(find.text('가입하기'));
            await tester.pumpAndSettle();
            expect(find.text('유효하지 않은 초대 코드입니다.'), findsOneWidget);
          }
          await tester.tap(find.byTooltip('뒤로'));
          await tester.pumpAndSettle();
          expect(find.byType(GroupListPage), findsOneWidget);
          expect(find.text('아직 참여한 모임이 없어요'), findsNothing);
          expect(find.text('요청을 완료하지 못했습니다. 다시 시도해주세요.'), findsOneWidget);
          expect(find.text('다시 시도'), findsOneWidget);
          repository.loadFailure = null;
          await tester.tap(find.text('다시 시도'));
          await tester.pumpAndSettle();
          expect(_groupCard, findsOneWidget);
          expect(find.text('다시 시도'), findsNothing);
        },
      );
    }
    testWidgets('목록 조회 실패 후 생성도 실패하고 닫으면 목록 오류와 재시도를 유지한다', (tester) async {
      final repository = FakeGroupRepository()
        ..groups = [makeGroup(MemberRole.member)]
        ..loadFailure = const GroupFailure(GroupFailureReason.unavailable);
      await _openGroups(tester, repository);
      expect(find.text('다시 시도'), findsOneWidget);
      await tester.tap(find.text('모임 만들기'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '새 모임');
      await tester.tap(find.text('다음'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '소개');
      await tester.tap(find.widgetWithText(FilledButton, '모임 만들기'));
      repository.pendingCreate.completeError(
        const GroupFailure(GroupFailureReason.unavailable),
      );
      await tester.pumpAndSettle();
      expect(find.text('요청을 완료하지 못했습니다. 다시 시도해주세요.'), findsOneWidget);
      await tester.tap(find.byTooltip('닫기'));
      await tester.pumpAndSettle();
      expect(find.byType(GroupListPage), findsOneWidget);
      expect(find.text('아직 참여한 모임이 없어요'), findsNothing);
      expect(find.text('다시 시도'), findsOneWidget);
    });

    testWidgets('중복 가입 후 기존 목록으로 돌아오면 가입 오류를 목록에 표시하지 않는다', (tester) async {
      final repository = FakeGroupRepository()
        ..groups = [makeGroup(MemberRole.member)]
        ..joinFailure = const GroupFailure(GroupFailureReason.conflict);
      final listState = await _openGroups(tester, repository);
      await _openForm(tester, '초대 코드로 가입');
      await tester.enterText(find.byType(TextFormField), 'CODE');
      await tester.tap(find.text('가입하기'));
      await tester.pumpAndSettle();

      expect(find.text('이미 참여 중인 모임입니다.'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'CODE'), findsOneWidget);
      await tester.tap(find.text('기존 모임 목록으로 이동'));
      await tester.pumpAndSettle();

      expect(tester.state(find.byType(GroupListPage)), same(listState));
      expect(_groupCard, findsOneWidget);
      expect(find.text('이미 참여 중인 모임입니다.'), findsNothing);
      expect(find.text('다시 시도'), findsNothing);
    });

    for (final useSystemBack in [false, true]) {
      testWidgets(
        '잘못된 코드 입력 후 ${useSystemBack ? '시스템 뒤로가기' : '상단 뒤로가기'}를 사용하면 가입 오류를 목록에 표시하지 않는다',
        (tester) async {
          final repository = FakeGroupRepository()
            ..groups = [makeGroup(MemberRole.member)]
            ..joinFailure = const GroupFailure(GroupFailureReason.notFound);
          final listState = await _openGroups(tester, repository);
          await _openForm(tester, '초대 코드로 가입');
          await tester.enterText(find.byType(TextFormField), 'WRONG');
          await tester.tap(find.text('가입하기'));
          await tester.pumpAndSettle();

          expect(find.text('유효하지 않은 초대 코드입니다.'), findsOneWidget);
          expect(find.widgetWithText(TextFormField, 'WRONG'), findsOneWidget);
          if (useSystemBack) {
            await tester.binding.handlePopRoute();
          } else {
            await tester.tap(find.byTooltip('뒤로'));
          }
          await tester.pumpAndSettle();

          expect(tester.state(find.byType(GroupListPage)), same(listState));
          expect(_groupCard, findsOneWidget);
          expect(find.text('유효하지 않은 초대 코드입니다.'), findsNothing);
          expect(find.text('다시 시도'), findsNothing);
        },
      );
    }

    testWidgets('생성 실패 후 닫으면 생성 오류를 목록에 표시하지 않는다', (tester) async {
      final repository = FakeGroupRepository()
        ..groups = [makeGroup(MemberRole.member)];
      final listState = await _openGroups(tester, repository);
      await _openForm(tester, '모임 만들기');
      await tester.enterText(find.byType(TextFormField), '새 모임');
      await tester.tap(find.text('다음'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '작성한 소개');
      await tester.tap(find.widgetWithText(FilledButton, '모임 만들기'));
      repository.pendingCreate.completeError(
        const GroupFailure(GroupFailureReason.unavailable),
      );
      await tester.pumpAndSettle();

      expect(find.text('요청을 완료하지 못했습니다. 다시 시도해주세요.'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '작성한 소개'), findsOneWidget);
      await tester.tap(find.byTooltip('닫기'));
      await tester.pumpAndSettle();

      expect(tester.state(find.byType(GroupListPage)), same(listState));
      expect(_groupCard, findsOneWidget);
      expect(find.text('요청을 완료하지 못했습니다. 다시 시도해주세요.'), findsNothing);
      expect(find.text('다시 시도'), findsNothing);
    });
  });

  group(GroupListPage, () {
    testWidgets('실제 목록 조회 실패는 안내하고 다시 시도하면 목록을 표시한다', (tester) async {
      final repository = FakeGroupRepository()
        ..groups = [makeGroup(MemberRole.member)]
        ..loadFailure = const GroupFailure(GroupFailureReason.unavailable);
      await _openGroups(tester, repository);

      expect(find.text('요청을 완료하지 못했습니다. 다시 시도해주세요.'), findsOneWidget);
      expect(find.text('다시 시도'), findsOneWidget);
      repository.loadFailure = null;
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();

      expect(_groupCard, findsOneWidget);
      expect(find.text('요청을 완료하지 못했습니다. 다시 시도해주세요.'), findsNothing);
      expect(find.text('다시 시도'), findsNothing);
    });
  });
}
