import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/core/network/auth_session.dart';
import 'package:moamoa/features/settlement/domain/entities/created_regular_due.dart';
import 'package:moamoa/features/settlement/domain/entities/current_settlement_application.dart';
import 'package:moamoa/features/settlement/domain/entities/dues_cycle.dart';
import 'package:moamoa/features/settlement/domain/entities/regular_due_input.dart';
import 'package:moamoa/features/settlement/domain/entities/regular_due_update.dart';
import 'package:moamoa/features/settlement/presentation/providers/settlement_providers.dart';
import 'package:moamoa/features/settlement/presentation/providers/settlement_repository_provider.dart';

import '../fakes/fake_settlement_repository.dart';

const _input = RegularDueInput(
  title: '회비',
  amount: 10000,
  cycle: DuesCycle.monthly,
  cycleDay: 'LAST',
  sendTime: '09:00',
  dueDays: 7,
  bankName: '국민',
  accountNumber: '1234',
  accountHolder: '김모아',
  postNotice: false,
  billCurrentPeriod: true,
);

void main() {
  late ProviderContainer container;
  late FakeSettlementRepository repo;
  setUp(() {
    repo = FakeSettlementRepository();
    container = ProviderContainer(
      overrides: [settlementRepositoryProvider.overrideWithValue(repo)],
    );
  });
  tearDown(() => container.dispose());
  group('regularDueActionsProvider', () {
    for (final billed in [false, true]) {
      test('실제 청구 결과 $billed 에 따라 정산 목록을 갱신한다', () async {
        var listReads = 0;
        repo.onList = (_) async {
          listReads++;
          return [];
        };
        repo.onListRegularDues = (_) async => [];
        repo.onCreateRegularDue = (_, _) async =>
            CreatedRegularDue(id: 9, currentPeriodBilled: billed);
        container.listen(settlementListProvider(7), (_, _) {});
        await container.read(settlementListProvider(7).future);
        container.listen(regularDueActionsProvider(7), (_, _) {});
        await container
            .read(regularDueActionsProvider(7).notifier)
            .create(_input);
        await container.pump();
        expect(listReads, billed ? 2 : 1);
        expect(
          container.read(regularDueActionsProvider(7)).createdRegularDueId,
          9,
        );
        expect(
          container.read(regularDueActionsProvider(7)).currentPeriodBilled,
          billed,
        );
      });
    }
    for (final application in [
      CurrentSettlementApplication.applied,
      CurrentSettlementApplication.notApplied,
      CurrentSettlementApplication.unknown,
    ]) {
      test(
        'Repository 반영 결과 ${application.name} 을 ${application.name} 상태로 유지한다',
        () async {
          repo.onUpdateRegularDue = (_, _, _) async => application;
          container.listen(regularDueActionsProvider(7), (_, _) {});
          await container
              .read(regularDueActionsProvider(7).notifier)
              .update(
                9,
                const RegularDueUpdate(
                  amount: 20000,
                  applyToCurrentSettlement: true,
                ),
              );
          expect(
            container.read(regularDueActionsProvider(7)).application,
            application,
          );
        },
      );
    }
    test('중복 등록은 처리 중 한 번만 실행한다', () async {
      final response = Completer<CreatedRegularDue>();
      var creates = 0;
      repo.onCreateRegularDue = (_, _) {
        creates++;
        return response.future;
      };
      container.listen(regularDueActionsProvider(7), (_, _) {});
      final actor = container.read(regularDueActionsProvider(7).notifier);
      final pending = actor.create(_input);
      await actor.create(_input);
      response.complete(
        const CreatedRegularDue(id: 9, currentPeriodBilled: false),
      );
      await pending;
      expect(creates, 1);
    });
    for (final fails in [false, true]) {
      test('세션 변경 전 회비 요청의 늦은 ${fails ? '실패' : '성공'}를 버린다', () async {
        final response = Completer<CreatedRegularDue>();
        repo.onCreateRegularDue = (_, _) => response.future;
        container.listen(regularDueActionsProvider(7), (_, _) {});
        final pending = container
            .read(regularDueActionsProvider(7).notifier)
            .create(_input);
        container.read(authSessionProvider.notifier).expire();
        if (fails) {
          response.completeError(
            const ApiException(code: ApiErrorCode.conflict),
          );
        } else {
          response.complete(
            const CreatedRegularDue(id: 9, currentPeriodBilled: true),
          );
        }
        await pending;
        expect(container.read(regularDueActionsProvider(7)).failure, isNull);
        expect(
          container.read(regularDueActionsProvider(7)).createdRegularDueId,
          isNull,
        );
        expect(
          container.read(regularDueActionsProvider(7)).currentPeriodBilled,
          isNull,
        );
      });
    }
  });
}
