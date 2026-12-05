import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/settlement/data/models/settlement_create_model.dart';

void main() {
  final fixture = <String, dynamic>{
    'settlementId': 40,
    'title': '회비',
    'totalAmount': 1000,
    'memberCount': 1,
    'status': 'IN_PROGRESS',
    'noticeId': null,
  };
  group(SettlementCreateModel, () {
    for (final value in [40, 40.0]) {
      test('정수 식별자 $value 는 값이 바뀌지 않는다', () {
        expect(
          SettlementCreateModel.fromJson({...fixture, 'settlementId': value})
              .settlementId,
          40,
        );
      });
    }
    for (final value in [40.5, '40', null, double.infinity]) {
      test('손상된 식별자 $value 는 다른 정산으로 바꾸지 않고 디코딩에 실패한다', () {
        expect(
          () => SettlementCreateModel.fromJson({
            ...fixture,
            'settlementId': value,
          }),
          throwsFormatException,
        );
      });
    }
    test('선택적 연결 식별자도 소수를 조용히 절삭하지 않는다', () {
      expect(
        () => SettlementCreateModel.fromJson({...fixture, 'noticeId': 12.5}),
        throwsFormatException,
      );
    });
    test('표시용 값에 식별자 규칙을 적용하지 않는다', () {
      expect(
        SettlementCreateModel.fromJson({...fixture, 'memberCount': -1})
            .memberCount,
        -1,
      );
    });
  });
}
