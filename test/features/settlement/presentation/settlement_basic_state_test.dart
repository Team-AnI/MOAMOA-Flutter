import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/core/network/auth_session.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_status.dart';
import 'package:moamoa/features/settlement/domain/usecases/create_settlement.dart';
import 'package:moamoa/features/settlement/presentation/providers/settlement_providers.dart';
import 'package:moamoa/features/settlement/presentation/providers/settlement_repository_provider.dart';

import '../fakes/fake_settlement_repository.dart';

CreateSettlementParams _params(int meetingId) => CreateSettlementParams(
  meetingId: meetingId,
  title: '식비',
  amount: '1,000',
  memberIds: const [3],
  bankName: '국민',
  accountNumber: '1234',
  accountHolder: '김모아',
  dueAt: DateTime(2026, 12, 10),
);

Settlement _item(int id) => Settlement(
  id: id,
  title: '$id 회비',
  totalAmount: 1000,
  memberCount: 1,
  dueAt: DateTime(2026, 12, 10),
  createdAt: DateTime(2026, 12, 1),
  status: SettlementStatus.inProgress,
);

void main() {
  late FakeSettlementRepository repo;
  late ProviderContainer container;
  var disposed = false;
  setUp(() {
    disposed = false;
    repo = FakeSettlementRepository();
    container = ProviderContainer(
      overrides: [settlementRepositoryProvider.overrideWithValue(repo)],
    );
  });
  tearDown(() {
    if (!disposed) container.dispose();
  });

  group('settlementListProvider', () {
    test('모임별 조회는 서로 다른 목록을 유지한다', () async {
      repo.onList = (meeting) async => [_item(meeting)];
      container.listen(settlementListProvider(7), (_, _) {});
      container.listen(settlementListProvider(8), (_, _) {});
      expect(
        (await container.read(settlementListProvider(7).future)).single.id,
        7,
      );
      expect(
        (await container.read(settlementListProvider(8).future)).single.id,
        8,
      );
    });
    test('세션 변경 전 늦은 목록이 새 조회 결과를 덮지 않는다', () async {
      final old = Completer<List<Settlement>>();
      var reads = 0;
      repo.onList = (_) =>
          ++reads == 1 ? old.future : Future.value([_item(41)]);
      container.listen(
        settlementListProvider(7),
        (_, _) {},
        fireImmediately: true,
      );
      await container.pump();
      container.read(authSessionProvider.notifier).expire();
      await container.pump();
      final fresh = await container.read(settlementListProvider(7).future);
      old.complete([_item(40)]);
      await container.pump();
      expect(fresh.single.id, 41);
      expect(
        container.read(settlementListProvider(7)).requireValue.single.id,
        41,
      );
      expect(reads, 2);
    });
  });

  group('settlementActionsProvider', () {
    test('같은 모임의 생성 요청은 처리 중 한 번만 실행한다', () async {
      final response = Completer<int>();
      var creates = 0;
      repo.onCreate = (_) {
        creates++;
        return response.future;
      };
      container.listen(settlementActionsProvider(7), (_, _) {});
      final actor = container.read(settlementActionsProvider(7).notifier);
      final first = actor.create(_params(7));
      final duplicate = actor.create(_params(7));
      expect(container.read(settlementActionsProvider(7)).isSubmitting, isTrue);
      response.complete(40);
      await Future.wait([first, duplicate]);
      expect(creates, 1);
      expect(
        container.read(settlementActionsProvider(7)).createdSettlementId,
        40,
      );
      expect(
        container.read(settlementActionsProvider(7)).isSubmitting,
        isFalse,
      );
    });
    test('다른 모임 입력은 해당 상태에서 서버 요청을 보내지 않는다', () async {
      var creates = 0;
      repo.onCreate = (_) async {
        creates++;
        return 40;
      };
      container.listen(settlementActionsProvider(7), (_, _) {});
      await container
          .read(settlementActionsProvider(7).notifier)
          .create(_params(8));
      expect(creates, 0);
      expect(
        container.read(settlementActionsProvider(7)).failure?.code,
        ApiErrorCode.validation,
      );
    });
    test('다른 모임 입력이 들어와도 진행 중 상태를 해제하지 않는다', () async {
      final response = Completer<int>();
      var creates = 0;
      repo.onCreate = (_) {
        creates++;
        return response.future;
      };
      container.listen(settlementActionsProvider(7), (_, _) {});
      final actor = container.read(settlementActionsProvider(7).notifier);
      final pending = actor.create(_params(7));
      await actor.create(_params(8));
      expect(container.read(settlementActionsProvider(7)).isSubmitting, isTrue);
      await actor.create(_params(7));
      response.complete(40);
      await pending;
      expect(creates, 1);
    });
    for (final fails in [false, true]) {
      test('세션 변경 전 명령의 늦은 ${fails ? '실패' : '성공'}를 새 상태에 쓰지 않는다', () async {
        final response = Completer<int>();
        repo.onCreate = (_) => response.future;
        container.listen(settlementActionsProvider(7), (_, _) {});
        final pending = container
            .read(settlementActionsProvider(7).notifier)
            .create(_params(7));
        container.read(authSessionProvider.notifier).expire();
        if (fails) {
          response.completeError(
            const ApiException(code: ApiErrorCode.conflict),
          );
        } else {
          response.complete(40);
        }
        await pending;
        expect(
          container.read(settlementActionsProvider(7)).createdSettlementId,
          isNull,
        );
        expect(container.read(settlementActionsProvider(7)).failure, isNull);
        expect(
          container.read(settlementActionsProvider(7)).isSubmitting,
          isFalse,
        );
      });
    }
    test('화면 구독이 닫혀도 같은 세션의 성공 후 공유 목록을 갱신한다', () async {
      var reads = 0;
      repo.onList = (_) async {
        reads++;
        return [];
      };
      container.listen(settlementListProvider(7), (_, _) {});
      await container.read(settlementListProvider(7).future);
      final response = Completer<int>();
      repo.onCreate = (_) => response.future;
      final sub = container.listen(settlementActionsProvider(7), (_, _) {});
      final pending = container
          .read(settlementActionsProvider(7).notifier)
          .create(_params(7));
      sub.close();
      await container.pump();
      response.complete(40);
      await pending;
      await container.pump();
      expect(reads, 2);
    });
    test('상태 컨테이너 종료 뒤 응답은 추가 오류 없이 버린다', () async {
      final response = Completer<int>();
      repo.onCreate = (_) => response.future;
      container.listen(settlementActionsProvider(7), (_, _) {});
      final pending = container
          .read(settlementActionsProvider(7).notifier)
          .create(_params(7));
      container.dispose();
      disposed = true;
      response.complete(40);
      await pending;
    });
  });
}
