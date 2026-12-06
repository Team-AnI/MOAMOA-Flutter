import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/core/network/auth_session.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_detail.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_edit_input.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_status.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_summary.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_type.dart';
import 'package:moamoa/features/settlement/presentation/providers/settlement_providers.dart';
import 'package:moamoa/features/settlement/presentation/providers/settlement_repository_provider.dart';
import 'package:moamoa/features/settlement/presentation/settlement_detail_request.dart';

import '../fakes/fake_settlement_repository.dart';

void main() {
  late ProviderContainer container;
  late FakeSettlementRepository repo;
  late SettlementDetail detail;
  var detailReads = 0;
  const key = SettlementDetailRequest(meetingId: 7, settlementId: 40);
  setUp(() {
    detail = SettlementDetail(
      id: 40,
      title: '식비',
      totalAmount: 1000,
      bankName: '국민',
      accountNumber: '1234',
      accountHolder: '김모아',
      dueAt: DateTime(2026, 12, 10),
      status: SettlementStatus.inProgress,
      settlementType: SettlementType.general,
      summary: const SettlementSummary(
        totalCount: 1,
        unpaidCount: 1,
        pendingCount: 0,
        paidCount: 0,
        paidAmount: 0,
      ),
      payments: const [],
    );
    repo = FakeSettlementRepository();
    detailReads = 0;
    repo.onDetail = (_, _) async {
      detailReads++;
      return detail;
    };
    repo.onList = (_) async => [];
    container = ProviderContainer(
      overrides: [settlementRepositoryProvider.overrideWithValue(repo)],
    );
  });
  tearDown(() => container.dispose());
  group('settlementActionsProvider 관리 명령', () {
    test('수정 구독을 닫아도 성공한 뒤 공유 상세를 다시 불러온다', () async {
      final response = Completer<void>();
      repo.onUpdate = (_, _, changes) async {
        await response.future;
        detail = detail.copyWith(title: changes.title!);
      };
      container.listen(settlementDetailProvider(key), (_, _) {});
      await container.read(settlementDetailProvider(key).future);
      final sub = container.listen(settlementActionsProvider(7), (_, _) {});
      final pending = container
          .read(settlementActionsProvider(7).notifier)
          .update(
            40,
            const SettlementEditInput(title: '변경 식비'),
            memberCount: 1,
            currentTotalAmount: 1000,
            settlementType: SettlementType.general,
          );
      sub.close();
      await container.pump();
      response.complete();
      await pending;
      await container.pump();
      await container.read(settlementDetailProvider(key).future);
      expect(detailReads, 2);
      expect(
        container.read(settlementDetailProvider(key)).requireValue.title,
        '변경 식비',
      );
    });
    for (final code in [
      ApiErrorCode.conflict,
      ApiErrorCode.unprocessableEntity,
    ]) {
      test('$code 뒤 최신 상세와 원래 오류를 함께 유지한다', () async {
        repo.onUpdate = (_, _, _) async {
          detail = detail.copyWith(status: SettlementStatus.completed);
          throw ApiException(code: code);
        };
        container.listen(settlementDetailProvider(key), (_, _) {});
        await container.read(settlementDetailProvider(key).future);
        container.listen(settlementActionsProvider(7), (_, _) {});
        await container
            .read(settlementActionsProvider(7).notifier)
            .update(
              40,
              const SettlementEditInput(title: '변경 식비'),
              memberCount: 1,
              currentTotalAmount: 1000,
              settlementType: SettlementType.general,
            );
        await container.pump();
        await container.read(settlementDetailProvider(key).future);
        expect(detailReads, 2);
        expect(
          container.read(settlementDetailProvider(key)).requireValue.status,
          SettlementStatus.completed,
        );
        expect(
          container.read(settlementActionsProvider(7)).failure?.code,
          code,
        );
        expect(
          container.read(settlementActionsProvider(7)).isSubmitting,
          isFalse,
        );
      });
    }
    test('취소와 환불도 선택한 모임·정산·납부 식별자를 전달한다', () async {
      repo.onCancel = (meeting, id, reason) async {
        expect((meeting, id, reason), (7, 40, '중복'));
      };
      repo.onRefund = (meeting, id, payment) async {
        expect((meeting, id, payment), (7, 40, 81));
      };
      container.listen(settlementActionsProvider(7), (_, _) {});
      final actor = container.read(settlementActionsProvider(7).notifier);
      await actor.cancel(40, reason: '중복');
      await actor.refund(40, 81);
      expect(container.read(settlementActionsProvider(7)).failure, isNull);
    });
    test('세션이 바뀐 뒤 예전 수정 오류를 새 상태에 쓰지 않는다', () async {
      final response = Completer<void>();
      repo.onUpdate = (_, _, _) => response.future;
      container.listen(settlementActionsProvider(7), (_, _) {});
      final pending = container
          .read(settlementActionsProvider(7).notifier)
          .update(
            40,
            const SettlementEditInput(title: '변경'),
            memberCount: 1,
            currentTotalAmount: 1000,
            settlementType: SettlementType.general,
          );
      container.read(authSessionProvider.notifier).expire();
      response.completeError(const ApiException(code: ApiErrorCode.conflict));
      await pending;
      expect(container.read(settlementActionsProvider(7)).failure, isNull);
    });
  });
}
