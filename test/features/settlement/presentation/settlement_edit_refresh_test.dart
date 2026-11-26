import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/features/group/domain/entities/group_member_profile.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/presentation/providers/group_members_providers.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/group/presentation/viewmodels/group_members_state.dart';
import 'package:moamoa/features/group/presentation/viewmodels/group_members_view_model.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement.dart';
import 'package:moamoa/features/settlement/presentation/pages/settlement_edit_page.dart';
import 'package:moamoa/features/settlement/presentation/providers/settlement_providers.dart';
import 'package:moamoa/features/settlement/presentation/settlement_routes.dart';
import 'package:moamoa/features/settlement/presentation/widgets/settlement_text_field.dart';

import 'settlement_review_test_support.dart' as support;

class _Members extends GroupMembersViewModel {
  _Members() : super(groupId: 7);

  @override
  GroupMembersState build() => GroupMembersState(
    hasLoaded: true,
    members: [
      for (var id = 1; id <= 10; id++)
        GroupMemberProfile(
          memberId: id,
          userName: '구성원 $id',
          role: id == 1 ? MemberRole.admin : MemberRole.member,
        ),
    ],
  );

  @override
  Future<void> refresh() async {}
}

class _Repository extends support.TestSettlementRepository {
  SettlementDetail value = support.detail.copyWith(
    dueAt: DateTime(2026, 12, 1),
  );
  int reads = 0;
  final updates = <SettlementEditInput>[];
  Completer<void>? updateGate;
  Completer<SettlementDetail>? readGate;

  @override
  Future<SettlementDetail> detail(int meetingId, int id) async {
    reads++;
    return readGate?.future ?? value;
  }

  @override
  Future<void> updateSettlement(
    int meetingId,
    int id,
    SettlementEditInput changes,
  ) async {
    updates.add(changes);
    await updateGate?.future;
  }
}

Future<void> _open(
  WidgetTester tester,
  _Repository repository, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(path: '/start', builder: (_, _) => const Scaffold()),
      ...settlementRoutes,
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        groupMyRoleProvider(7).overrideWith((ref) async => MemberRole.admin),
        groupMembersProvider(7).overrideWith(_Members.new),
        settlementRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  unawaited(router.push<void>('/meetings/7/settlements/40/edit'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Finder _field(int index) {
  const labels = ['정산 이름', '총 정산 금액', '은행', '계좌번호', '예금주'];
  return find.descendant(
    of: find.byWidgetPredicate(
      (widget) =>
          widget is SettlementTextField && widget.label == labels[index],
    ),
    matching: find.byType(TextFormField),
  );
}

String _text(WidgetTester tester, int index) =>
    tester.widget<TextFormField>(_field(index)).controller!.text;

Future<void> _scrollToTop(WidgetTester tester) async {
  tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position
      .jumpTo(0);
  await tester.pump();
}

Future<void> _waitForNotice(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
  expect(find.byType(SnackBar), findsNothing);
}

Future<void> _toggle(WidgetTester tester, int id) async {
  final checkbox = find.widgetWithText(CheckboxListTile, '구성원 $id');
  await tester.scrollUntilVisible(
    checkbox,
    140,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(checkbox);
  await tester.pumpAndSettle();
  await tester.tap(checkbox);
  await tester.pump();
}

Future<void> _failSaveAndRefresh(
  WidgetTester tester,
  _Repository repository, {
  ApiErrorCode code = ApiErrorCode.conflict,
}) async {
  repository.updateGate = Completer<void>();
  await tester.tap(find.text('저장하기'));
  await tester.pump();
  repository.readGate = Completer<SettlementDetail>();
  repository.updateGate!.completeError(ApiException(code: code));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  expect(repository.reads, 2);
}

void main() {
  group(SettlementEditPage, () {
    for (final amount in ['1500000', '1,500,000']) {
      testWidgets('$amount 입력을 검증한 값으로 저장한다', (tester) async {
        final repository = _Repository();
        await _open(tester, repository);
        await tester.enterText(_field(1), amount);
        await tester.tap(find.text('저장하기'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(repository.updates.single.totalAmount, 1500000);
        expect(find.byType(SettlementEditPage), findsNothing);
      });
    }

    testWidgets('금액을 바꾸지 않아도 늘어난 대상 인원보다 적으면 제출하지 않는다', (tester) async {
      final repository = _Repository()
        ..value = support.detail.copyWith(
          totalAmount: 5,
          summary: support.detail.summary.copyWith(
            totalCount: 3,
            unpaidCount: 3,
          ),
          payments: [
            for (var id = 1; id <= 3; id++)
              support.detail.payments.single.copyWith(
                id: 80 + id,
                memberId: id,
                amount: id == 3 ? 1 : 2,
              ),
          ],
        );
      await _open(tester, repository);
      for (var id = 4; id <= 10; id++) {
        await _toggle(tester, id);
      }
      await tester.tap(find.text('저장하기'));
      await tester.pumpAndSettle();

      expect(repository.updates, isEmpty);
      expect(find.text('총 금액을 확인해 주세요.'), findsOneWidget);
      expect(find.byType(Form), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final code in [
      ApiErrorCode.conflict,
      ApiErrorCode.unprocessableEntity,
    ]) {
      testWidgets('${code.name} 후 재조회하는 동안 초안을 유지하고 중복 저장을 막는다', (
        tester,
      ) async {
        final repository = _Repository();
        await _open(tester, repository);
        await tester.enterText(_field(0), '작성 중인 정산 제목');
        await tester.enterText(_field(1), '18000');
        await _toggle(tester, 4);
        await _failSaveAndRefresh(tester, repository, code: code);
        await _scrollToTop(tester);

        expect(find.byType(Form), findsOneWidget);
        expect(_text(tester, 0), '작성 중인 정산 제목');
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNull,
        );
        // 오류 안내가 저장 버튼을 가리지 않도록 표시 시간이 끝날 때까지 기다립니다.
        await _waitForNotice(tester);
        await tester.tap(find.text('저장하기'));
        await tester.pump();
        expect(repository.updates, hasLength(1));

        repository.readGate!.complete(repository.value);
        await tester.pumpAndSettle();
        expect(_text(tester, 0), '작성 중인 정산 제목');
        expect(_text(tester, 1), '18000');
        repository.updateGate = null;
        await tester.tap(find.text('저장하기'));
        await tester.pumpAndSettle();
        expect(repository.updates, hasLength(2));
        expect(repository.updates.last.memberIds, [3, 4]);
        expect(repository.updates.last.totalAmount, 18000);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('재조회가 실패해도 다시 시도하면 작성하던 초안으로 돌아온다', (tester) async {
      final repository = _Repository();
      await _open(tester, repository);
      await tester.enterText(_field(0), '보존할 제목');
      await _failSaveAndRefresh(tester, repository);
      repository.readGate!.completeError(
        const ApiException(code: ApiErrorCode.network),
      );
      await tester.pumpAndSettle();

      expect(find.text('정산 정보를 불러오지 못했어요.'), findsOneWidget);
      expect(find.byType(Form), findsNothing);
      repository.readGate = null;
      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();
      expect(repository.reads, 3);
      expect(_text(tester, 0), '보존할 제목');
      expect(tester.takeException(), isNull);
    });

    testWidgets('재조회에서 납부 기록이 생기면 금액·대상을 최신 값으로 잠그고 제목만 재시도한다', (tester) async {
      final repository = _Repository();
      await _open(tester, repository);
      await tester.enterText(_field(0), '보존할 제목');
      await tester.enterText(_field(1), '18000');
      await _toggle(tester, 4);
      await _failSaveAndRefresh(tester, repository);
      repository.readGate!.complete(
        repository.value.copyWith(
          payments: [
            repository.value.payments.single.copyWith(
              status: PaymentStatus.pending,
              submittedAt: DateTime(2026, 11, 24),
            ),
          ],
          summary: repository.value.summary.copyWith(
            unpaidCount: 0,
            pendingCount: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _scrollToTop(tester);

      expect(_text(tester, 0), '보존할 제목');
      expect(_text(tester, 1), '15000');
      expect(tester.widget<TextFormField>(_field(1)).enabled, isFalse);
      expect(
        tester
            .widget<CheckboxListTile>(
              find.widgetWithText(CheckboxListTile, '구성원 3'),
            )
            .onChanged,
        isNull,
      );
      repository.updateGate = null;
      await _waitForNotice(tester);
      await tester.tap(find.text('저장하기'));
      await tester.pumpAndSettle();
      expect(repository.updates, hasLength(2));
      expect(repository.updates.last.title, '보존할 제목');
      expect(repository.updates.last.totalAmount, isNull);
      expect(repository.updates.last.memberIds, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('초안은 보존하고 직접 바꾸지 않은 항목은 재조회한 서버 값을 따른다', (tester) async {
      final repository = _Repository();
      await _open(tester, repository);
      await tester.enterText(_field(0), '보존할 제목');
      await _failSaveAndRefresh(tester, repository);
      repository.readGate!.complete(
        repository.value.copyWith(bankName: '신한은행', totalAmount: 17000),
      );
      await tester.pumpAndSettle();
      expect(_text(tester, 0), '보존할 제목');
      expect(_text(tester, 1), '17000');
      await _waitForNotice(tester);
      repository.updateGate = null;
      await tester.tap(find.text('저장하기'));
      await tester.pumpAndSettle();
      expect(repository.updates, hasLength(2));
      expect(repository.updates.last.title, '보존할 제목');
      expect(repository.updates.last.totalAmount, isNull);
      expect(repository.updates.last.bankName, isNull);
    });

    for (final status in [
      SettlementStatus.completed,
      SettlementStatus.canceled,
    ]) {
      testWidgets('재조회한 상태가 ${status.name}이면 수정 폼을 제거한다', (tester) async {
        final repository = _Repository();
        await _open(tester, repository);
        await tester.enterText(_field(0), '제출하지 않을 초안');
        await _failSaveAndRefresh(tester, repository);
        repository.readGate!.complete(
          repository.value.copyWith(status: status),
        );
        await tester.pumpAndSettle();

        expect(find.byType(Form, skipOffstage: false), findsNothing);
        expect(find.text('진행 중인 정산만 수정할 수 있어요.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    for (final code in [
      ApiErrorCode.unauthorized,
      ApiErrorCode.forbidden,
      ApiErrorCode.notFound,
    ]) {
      testWidgets('재조회가 ${code.name}이면 초안을 제거하고 다시 열 때 서버 값으로 시작한다', (
        tester,
      ) async {
        final repository = _Repository();
        await _open(tester, repository);
        await tester.enterText(_field(0), '보호된 초안');
        await _failSaveAndRefresh(tester, repository);
        repository.readGate!.completeError(ApiException(code: code));
        await tester.pumpAndSettle();

        expect(find.byType(Form, skipOffstage: false), findsNothing);
        expect(find.text('정산 정보를 불러오지 못했어요.'), findsOneWidget);
        repository.readGate = null;
        await tester.tap(find.text('다시 시도'));
        await tester.pumpAndSettle();
        expect(_text(tester, 0), repository.value.title);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('최초 조회 중에는 비어 있는 폼 대신 로딩을 표시한다', (tester) async {
      final repository = _Repository()
        ..readGate = Completer<SettlementDetail>();
      await _open(tester, repository, settle: false);
      expect(find.byType(Form), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      repository.readGate!.complete(repository.value);
      await tester.pumpAndSettle();
      expect(find.byType(Form), findsOneWidget);
    });
  });
}
