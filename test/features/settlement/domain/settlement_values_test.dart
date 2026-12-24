import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/settlement/domain/entities/dues_cycle.dart';
import 'package:moamoa/features/settlement/domain/entities/payment_status.dart';
import 'package:moamoa/features/settlement/domain/entities/regular_due_input.dart';
import 'package:moamoa/features/settlement/domain/entities/regular_due_update.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_payment.dart';
import 'package:moamoa/features/settlement/domain/entities/settlement_status.dart';

void main() {
  group(SettlementStatus, () {
    for (final entry in {
      'IN_PROGRESS': SettlementStatus.inProgress,
      'COMPLETED': SettlementStatus.completed,
      'CANCELED': SettlementStatus.canceled,
    }.entries) {
      test('${entry.key} 응답을 ${entry.value.name} 상태로 해석한다', () {
        expect(SettlementStatus.fromServer(entry.key), entry.value);
      });
    }

    test('알 수 없거나 없는 응답은 진행 중으로 추정하지 않고 unknown으로 해석한다', () {
      expect(
        SettlementStatus.fromServer('FUTURE_STATUS'),
        SettlementStatus.unknown,
      );
      expect(SettlementStatus.fromServer(null), SettlementStatus.unknown);
    });
  });

  group(PaymentStatus, () {
    for (final entry in {
      'UNPAID': PaymentStatus.unpaid,
      'PENDING': PaymentStatus.pending,
      'PAID': PaymentStatus.paid,
      'REFUNDED': PaymentStatus.refunded,
    }.entries) {
      test('${entry.key} 응답을 ${entry.value.name} 상태로 해석한다', () {
        expect(PaymentStatus.fromServer(entry.key), entry.value);
      });
    }

    test('알 수 없거나 없는 응답은 미납으로 추정하지 않고 unknown으로 해석한다', () {
      expect(PaymentStatus.fromServer('FUTURE_STATUS'), PaymentStatus.unknown);
      expect(PaymentStatus.fromServer(null), PaymentStatus.unknown);
    });
  });

  group(DuesCycle, () {
    for (final entry in {
      'WEEKLY': DuesCycle.weekly,
      'MONTHLY': DuesCycle.monthly,
    }.entries) {
      test('${entry.key} 주기를 해석하고 같은 서버 값으로 표현한다', () {
        final cycle = DuesCycle.fromServer(entry.key);

        expect(cycle, entry.value);
        expect(cycle.serverValue, entry.key);
      });
    }

    test('알 수 없는 주기는 서버 요청 값으로 변환할 수 없다', () {
      expect(() => DuesCycle.unknown.serverValue, throwsStateError);
    });

    test('알 수 없거나 없는 응답은 월간으로 추정하지 않고 unknown으로 해석한다', () {
      expect(DuesCycle.fromServer('YEARLY'), DuesCycle.unknown);
      expect(DuesCycle.fromServer(null), DuesCycle.unknown);
    });
  });

  group(SettlementPayment, () {
    test('내 납부 내역은 회원 정보 없이 납부 ID와 상태를 유지한다', () {
      const mine = SettlementPayment(
        id: 81,
        amount: 15000,
        status: PaymentStatus.unpaid,
      );
      expect(mine.memberId, isNull);
      expect(mine.userName, isNull);
      expect(mine.id, 81);
      expect(mine.status, PaymentStatus.unpaid);
      expect(mine.confirmedAt, isNull);
      expect(mine.rejectionReason, isNull);
    });

    test('관리자 목록은 탈퇴한 사용자도 회원 ID와 서버 표시 이름을 유지한다', () {
      const payment = SettlementPayment(
        id: 81,
        amount: 15000,
        status: PaymentStatus.paid,
        memberId: 3,
        userName: '탈퇴한 사용자',
      );
      final refunded = payment.copyWith(status: PaymentStatus.refunded);
      expect(refunded.memberId, 3);
      expect(refunded.userName, '탈퇴한 사용자');
    });

    test('본인 내역은 환불 상태로 복사해도 확인 일시를 유지한다', () {
      final confirmedAt = DateTime.parse('2026-12-24T10:00:00+09:00');
      final refundedAt = DateTime.parse('2026-12-24T11:00:00+09:00');
      final payment = SettlementPayment(
        id: 81,
        amount: 15000,
        status: PaymentStatus.paid,
        confirmedAt: confirmedAt,
      );

      final refunded = payment.copyWith(
        status: PaymentStatus.refunded,
        refundedAt: refundedAt,
      );

      expect(refunded.confirmedAt, confirmedAt);
      expect(refunded.refundedAt, refundedAt);
      expect(refunded.memberId, isNull);
      expect(refunded.userName, isNull);
      expect(payment.status, PaymentStatus.paid);
      expect(payment.refundedAt, isNull);
    });

    test('관리자 내역은 표시 이름을 바꿔 복사해도 회원 ID와 반려 사유를 유지한다', () {
      const payment = SettlementPayment(
        id: 82,
        amount: 15000,
        status: PaymentStatus.unpaid,
        memberId: 3,
        userName: '김모아',
        rejectionReason: '입금 내역을 확인할 수 없습니다.',
      );

      final updated = payment.copyWith(userName: '탈퇴한 사용자');

      expect(updated.memberId, 3);
      expect(updated.rejectionReason, payment.rejectionReason);
      expect(updated.confirmedAt, isNull);
      expect(payment.userName, '김모아');
    });

    test('상세 이력 값을 명시적 null로 비워도 원본 값은 유지된다', () {
      final confirmedAt = DateTime.parse('2026-12-24T10:00:00+09:00');
      final approved = SettlementPayment(
        id: 81,
        amount: 15000,
        status: PaymentStatus.paid,
        confirmedAt: confirmedAt,
      );
      const rejected = SettlementPayment(
        id: 82,
        amount: 15000,
        status: PaymentStatus.unpaid,
        rejectionReason: '입금 내역을 확인할 수 없습니다.',
      );

      expect(approved.copyWith(confirmedAt: null).confirmedAt, isNull);
      expect(rejected.copyWith(rejectionReason: null).rejectionReason, isNull);
      expect(approved.confirmedAt, confirmedAt);
      expect(rejected.rejectionReason, '입금 내역을 확인할 수 없습니다.');
    });
  });

  group(RegularDueInput, () {
    for (final entry in {
      '주간': DuesCycle.weekly,
      '월간': DuesCycle.monthly,
    }.entries) {
      test('${entry.key} 주기로 생성하면 해당 주기를 유지한다', () {
        expect(_input(cycle: entry.value).cycle, entry.value);
      });
    }

    test('지원하지 않는 응답 주기를 요청 입력에 지정하면 생성 시 단언에 실패한다', () {
      expect(
        () => _input(cycle: DuesCycle.fromServer('YEARLY')),
        throwsAssertionError,
      );
    });

    test('복사할 때 unknown 주기를 지정하면 단언에 실패하고 원본은 유지된다', () {
      final original = _input(cycle: DuesCycle.monthly);

      expect(
        () => original.copyWith(cycle: DuesCycle.unknown),
        throwsAssertionError,
      );
      expect(original.cycle, DuesCycle.monthly);
    });
  });

  group(RegularDueUpdate, () {
    for (final entry in {
      '주간': DuesCycle.weekly,
      '월간': DuesCycle.monthly,
    }.entries) {
      test('${entry.key} 주기로 변경하면 해당 주기를 유지한다', () {
        expect(RegularDueUpdate(cycle: entry.value).cycle, entry.value);
      });
    }

    test('지원하지 않는 응답 주기를 부분 수정에 지정하면 생성 시 단언에 실패한다', () {
      expect(
        () => RegularDueUpdate(cycle: DuesCycle.fromServer('YEARLY')),
        throwsAssertionError,
      );
    });

    test('복사할 때 unknown 주기를 지정하면 단언에 실패하고 원본은 유지된다', () {
      const original = RegularDueUpdate(cycle: DuesCycle.weekly);

      expect(
        () => original.copyWith(cycle: DuesCycle.unknown),
        throwsAssertionError,
      );
      expect(original.cycle, DuesCycle.weekly);
    });

    test('주기를 지정하지 않으면 미변경으로 유지하고 전송 값 변환을 생략한다', () {
      const unchanged = RegularDueUpdate();

      expect(unchanged.cycle, isNull);
      expect(unchanged.cycle?.serverValue, isNull);
      expect(unchanged.isEmpty, isTrue);
    });

    test('복사할 때 주기를 null로 바꾸면 미변경을 허용하고 원본은 유지된다', () {
      const original = RegularDueUpdate(cycle: DuesCycle.weekly);
      final unchanged = original.copyWith(cycle: null);

      expect(unchanged.cycle, isNull);
      expect(unchanged.isEmpty, isTrue);
      expect(original.cycle, DuesCycle.weekly);
    });

    test('변경할 항목과 이번 회차 반영 요청이 없으면 빈 변경으로 판단한다', () {
      expect(const RegularDueUpdate().isEmpty, isTrue);
    });

    test('활성 여부 false는 변경하지 않는 null과 구분한다', () {
      const change = RegularDueUpdate(isActive: false);

      expect(change.isEmpty, isFalse);
      expect(change.isActive, isFalse);
      expect(change.postNotice, isNull);
    });

    test('공지 여부 false는 변경하지 않는 null과 구분한다', () {
      const change = RegularDueUpdate(postNotice: false);

      expect(change.isEmpty, isFalse);
      expect(change.postNotice, isFalse);
      expect(change.isActive, isNull);
    });

    test('납부 기한 0일은 변경하지 않는 null과 구분한다', () {
      const change = RegularDueUpdate(dueDays: 0);

      expect(change.isEmpty, isFalse);
      expect(change.dueDays, 0);
      expect(change.amount, isNull);
    });

    test('이번 회차 반영을 요청하면 빈 변경으로 판단하지 않는다', () {
      expect(
        const RegularDueUpdate(applyToCurrentSettlement: true).isEmpty,
        isFalse,
      );
    });
  });
}

RegularDueInput _input({required DuesCycle cycle}) => RegularDueInput(
  title: '정기 회비',
  amount: 10000,
  cycle: cycle,
  cycleDay: cycle == DuesCycle.weekly ? 'MON' : '10',
  sendTime: '09:00',
  dueDays: 7,
  bankName: '국민은행',
  accountNumber: '123456',
  accountHolder: '김모아',
  postNotice: false,
);
