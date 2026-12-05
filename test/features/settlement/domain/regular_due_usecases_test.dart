import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/features/settlement/domain/entities/created_regular_due.dart';
import 'package:moamoa/features/settlement/domain/entities/current_settlement_application.dart';
import 'package:moamoa/features/settlement/domain/entities/dues_cycle.dart';
import 'package:moamoa/features/settlement/domain/entities/regular_due_input.dart';
import 'package:moamoa/features/settlement/domain/entities/regular_due_update.dart';
import 'package:moamoa/features/settlement/domain/usecases/create_regular_due.dart';
import 'package:moamoa/features/settlement/domain/usecases/delete_regular_due.dart';
import 'package:moamoa/features/settlement/domain/usecases/get_regular_dues.dart';
import 'package:moamoa/features/settlement/domain/usecases/update_regular_due.dart';

import '../fakes/fake_settlement_repository.dart';

const _input = RegularDueInput(
  title: ' 월 회비 ',
  amount: 10000,
  cycle: DuesCycle.monthly,
  cycleDay: 'LAST',
  sendTime: '09:00',
  dueDays: 0,
  bankName: ' 국민 ',
  accountNumber: ' 1234 ',
  accountHolder: ' 김모아 ',
  postNotice: false,
  billCurrentPeriod: true,
);

void main() {
  late FakeSettlementRepository repo;
  setUp(() => repo = FakeSettlementRepository());
  group(CreateRegularDue, () {
    test('정리한 입력과 즉시 청구 요청을 보내고 실제 청구 결과를 유지한다', () async {
      const result = CreatedRegularDue(id: 9, currentPeriodBilled: true);
      repo.onCreateRegularDue = (meeting, input) async {
        expect(meeting, 7);
        expect(input.title, '월 회비');
        expect(input.bankName, '국민');
        expect(input.accountNumber, '1234');
        expect(input.accountHolder, '김모아');
        expect(input.dueDays, 0);
        expect(input.billCurrentPeriod, isTrue);
        return result;
      };
      expect(
        await CreateRegularDueImpl(settlementRepository: repo)(
          const CreateRegularDueParams(meetingId: 7, input: _input),
        ),
        same(result),
      );
    });
    final invalid = {
      '금액0': _input.copyWith(amount: 0),
      '금액5000001': _input.copyWith(amount: 5000001),
      '기한음수': _input.copyWith(dueDays: -1),
      '제목51자': _input.copyWith(title: '가' * 51),
      '공백계좌': _input.copyWith(accountNumber: ' '),
      '알수없는주기': _input.copyWith(cycle: DuesCycle.unknown),
      '월29일': _input.copyWith(cycleDay: '29'),
      '주간숫자지정일': _input.copyWith(cycle: DuesCycle.weekly, cycleDay: '10'),
      '24시': _input.copyWith(sendTime: '24:00'),
    };
    for (final entry in invalid.entries) {
      test('${entry.key}이면 저장소를 호출하지 않고 검증 예외가 발생한다', () async {
        var calls = 0;
        repo.onCreateRegularDue = (_, _) async {
          calls++;
          return const CreatedRegularDue(id: 9, currentPeriodBilled: false);
        };
        await expectLater(
          CreateRegularDueImpl(settlementRepository: repo)(
            CreateRegularDueParams(meetingId: 7, input: entry.value),
          ),
          throwsA(
            isA<ApiException>().having(
              (e) => e.code,
              'code',
              ApiErrorCode.validation,
            ),
          ),
        );
        expect(calls, 0);
      });
    }
    test('명세의 한 자리 시각과 금액 상한·주간 지정일을 허용한다', () async {
      repo.onCreateRegularDue = (_, input) async {
        expect(input.amount, 5000000);
        expect(input.sendTime, '9:00');
        return const CreatedRegularDue(id: 9, currentPeriodBilled: false);
      };
      await CreateRegularDueImpl(settlementRepository: repo)(
        CreateRegularDueParams(
          meetingId: 7,
          input: _input.copyWith(
            amount: 5000000,
            cycle: DuesCycle.weekly,
            cycleDay: 'MON',
            sendTime: '9:00',
          ),
        ),
      );
    });
  });
  group(UpdateRegularDue, () {
    for (final application in [
      CurrentSettlementApplication.applied,
      CurrentSettlementApplication.notApplied,
      CurrentSettlementApplication.unknown,
    ]) {
      test(
        'Repository 반영 결과 ${application.name}을 ${application.name}으로 해석한다',
        () async {
          repo.onUpdateRegularDue = (meeting, id, changes) async {
            expect((meeting, id), (7, 9));
            expect(changes.title, '변경 회비');
            expect(changes.postNotice, isFalse);
            expect(changes.dueDays, 0);
            expect(changes.amount, isNull);
            return application;
          };
          expect(
            await UpdateRegularDueImpl(settlementRepository: repo)(
              const UpdateRegularDueParams(
                meetingId: 7,
                regularDuesId: 9,
                changes: RegularDueUpdate(
                  title: ' 변경 회비 ',
                  postNotice: false,
                  dueDays: 0,
                  applyToCurrentSettlement: true,
                ),
              ),
            ),
            application,
          );
        },
      );
    }
    test('이번 회차 반영을 요청하지 않으면 notRequested로 구분한다', () async {
      repo.onUpdateRegularDue = (_, _, _) async =>
          CurrentSettlementApplication.notRequested;
      expect(
        await UpdateRegularDueImpl(settlementRepository: repo)(
          const UpdateRegularDueParams(
            meetingId: 7,
            regularDuesId: 9,
            changes: RegularDueUpdate(isActive: false),
          ),
        ),
        CurrentSettlementApplication.notRequested,
      );
    });
    test('서버 충돌은 반영 실패 결과로 바꾸지 않고 원래 예외를 전달한다', () async {
      const error = ApiException(code: ApiErrorCode.conflict);
      repo.onUpdateRegularDue = (_, _, _) async => throw error;
      await expectLater(
        UpdateRegularDueImpl(settlementRepository: repo)(
          const UpdateRegularDueParams(
            meetingId: 7,
            regularDuesId: 9,
            changes: RegularDueUpdate(amount: 20000),
          ),
        ),
        throwsA(same(error)),
      );
    });
  });
  group(GetRegularDues, () {
    test('선택한 모임을 조회하고 빈 설정 목록을 유지한다', () async {
      repo.onListRegularDues = (meeting) async {
        expect(meeting, 7);
        return [];
      };
      expect(
        await GetRegularDuesImpl(settlementRepository: repo)(
          const GetRegularDuesParams(meetingId: 7),
        ),
        isEmpty,
      );
    });
  });
  group(DeleteRegularDue, () {
    test('선택한 모임과 설정만 삭제 요청한다', () async {
      var calls = 0;
      repo.onDeleteRegularDue = (meeting, id) async {
        expect((meeting, id), (7, 9));
        calls++;
      };
      await DeleteRegularDueImpl(settlementRepository: repo)(
        const DeleteRegularDueParams(meetingId: 7, regularDuesId: 9),
      );
      expect(calls, 1);
    });
  });
}
