import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_edit_input.dart';
import 'package:moamoa/features/settlement/domain/usecases/update_settlement.dart';

import '../presentation/settlement_review_test_support.dart' as support;

class _Repository extends support.TestSettlementRepository {
  final updates = <SettlementEditInput>[];

  @override
  Future<void> updateSettlement(
    int meetingId,
    int id,
    SettlementEditInput changes,
  ) async => updates.add(changes);
}

void main() {
  group(UpdateSettlementImpl, () {
    late _Repository repository;
    late UpdateSettlementImpl update;

    setUp(() {
      repository = _Repository();
      update = UpdateSettlementImpl(settlementRepository: repository);
    });

    Future<void> save(SettlementEditInput changes) => update(
      UpdateSettlementParams(
        meetingId: 7,
        settlementId: 40,
        changes: changes,
        memberCount: 3,
        currentTotalAmount: 5,
      ),
    );

    test('대상만 늘어나도 기존 금액보다 인원이 많으면 요청하지 않는다', () async {
      await expectLater(
        save(const SettlementEditInput(memberIds: [1, 2, 3, 4, 5, 6])),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            ApiErrorCode.validation,
          ),
        ),
      );
      expect(repository.updates, isEmpty);
    });

    test('금액과 인원이 같아도 유효하며 변경하지 않은 금액은 PATCH에서 생략한다', () async {
      await save(const SettlementEditInput(memberIds: [1, 2, 3, 4, 5]));
      expect(repository.updates.single.memberIds, [1, 2, 3, 4, 5]);
      expect(repository.updates.single.totalAmount, isNull);
    });

    test('금액만 바꾸면 기존 인원수를 기준으로 최소 금액을 검사한다', () async {
      await expectLater(
        save(const SettlementEditInput(totalAmount: 2)),
        throwsA(isA<ApiException>()),
      );
      expect(repository.updates, isEmpty);
    });

    test('금액과 대상을 함께 바꾸면 변경 후의 조합을 검사한다', () async {
      await save(const SettlementEditInput(totalAmount: 2, memberIds: [1, 2]));
      expect(repository.updates.single.totalAmount, 2);
      expect(repository.updates.single.memberIds, [1, 2]);
    });
  });
}
