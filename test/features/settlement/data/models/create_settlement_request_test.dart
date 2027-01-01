import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/settlement/data/models/create_settlement_request.dart';

void main() {
  final request = CreateSettlementRequest(
    meetingId: 7,
    title: 'QA 정산',
    totalAmount: 45000,
    memberIds: [3, 5, 7],
    bankName: 'QA 은행',
    accountNumber: '1234567890',
    accountHolder: 'QA 사용자',
    dueAt: DateTime.parse('2026-12-31T23:59:00+09:00'),
  );

  group(CreateSettlementRequest, () {
    test('문자열로 바꾸면 계좌번호·은행명·예금주를 출력하지 않는다', () {
      final description = request.toString();

      expect(description, isNot(contains(request.accountNumber)));
      expect(description, isNot(contains(request.bankName)));
      expect(description, isNot(contains(request.accountHolder)));
    });

    test('계좌번호를 바꿔 복사해도 변경 전후 계좌번호를 출력하지 않는다', () {
      final copied = request.copyWith(accountNumber: '9876543210');

      expect(copied.accountNumber, '9876543210');
      expect(copied.toString(), isNot(contains(request.accountNumber)));
      expect(copied.toString(), isNot(contains(copied.accountNumber)));
    });

    test('문자열로 출력한 뒤에도 실제 전송 JSON의 계좌번호를 유지한다', () {
      request.toString();

      expect(request.toJson()['accountNumber'], request.accountNumber);
    });

    test('JSON으로 다시 생성해도 계좌번호를 유지하고 문자열에는 출력하지 않는다', () {
      final decoded = CreateSettlementRequest.fromJson({
        'meetingId': request.meetingId,
        ...request.toJson(),
      });

      expect(decoded, request);
      expect(decoded.accountNumber, request.accountNumber);
      expect(decoded.toString(), isNot(contains(request.accountNumber)));
    });
  });
}
