import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_type.dart';

void main() {
  group(SettlementType, () {
    test('GENERAL 응답을 일반 정산으로 해석한다', () {
      expect(SettlementType.fromServer('GENERAL'), SettlementType.general);
    });
    test('REGULAR_DUES 응답을 정기 회비 회차로 해석한다', () {
      expect(
        SettlementType.fromServer('REGULAR_DUES'),
        SettlementType.regularDues,
      );
    });
    test('없거나 모르는 값은 일반 정산으로 추정하지 않고 unknown으로 해석한다', () {
      expect(SettlementType.fromServer(null), SettlementType.unknown);
      expect(SettlementType.fromServer('FUTURE'), SettlementType.unknown);
    });
  });
}
