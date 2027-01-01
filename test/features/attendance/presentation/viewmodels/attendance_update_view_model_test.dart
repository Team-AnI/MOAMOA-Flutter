import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_list_request.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_member.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_status.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_update_request.dart';
import 'package:moamoa/features/attendance/presentation/providers/attendance_providers.dart';
import 'package:moamoa/features/attendance/presentation/viewmodels/attendance_update_status.dart';

import '../../fakes/applying_attendance_repository.dart';
import '../../fakes/fake_attendance_repository.dart';

/// 저장만 거절하는 저장소입니다. 현황 조회는 그대로 됩니다.
class _RejectingRepository extends FakeAttendanceRepository {
  @override
  Future<void> updateAttendances(AttendanceUpdateRequest request) async {
    updateCalls.add(request);
    throw const AppFailure.unprocessable(message: '취소된 일정입니다.');
  }
}

/// 저장이 [completer] 가 끝날 때까지 끝나지 않는 저장소입니다.
class _SlowRepository extends FakeAttendanceRepository {
  final completer = Completer<void>();

  @override
  Future<void> updateAttendances(AttendanceUpdateRequest request) async {
    await completer.future;
    return super.updateAttendances(request);
  }
}

void main() {
  const request = AttendanceListRequest(meetingId: 1, scheduleId: 20);
  const unchecked = AttendanceMember(
    memberId: 3,
    userName: '김모아',
    profileColor: ProfileColor.lightBlue,
  );
  late ProviderContainer container;

  void start(FakeAttendanceRepository fake) {
    fake.attendances = [unchecked];
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [attendanceRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    // 출석 관리 화면처럼 현황과 저장 상태를 듣고 있게 합니다.
    container.listen(attendancesProvider(request), (_, _) {});
    container.listen(attendanceUpdateProvider(request), (_, _) {});
  }

  group('AttendanceUpdateViewModel', () {
    test('칩을 고르면 그 구성원만 담아 저장하고 성공 상태가 되며 현황을 다시 불러온다', () async {
      final fake = ApplyingAttendanceRepository();
      start(fake);
      await container.read(attendancesProvider(request).future);

      await container
          .read(attendanceUpdateProvider(request).notifier)
          .pick(memberId: 3, status: AttendanceStatus.late);
      final members = await container.read(attendancesProvider(request).future);

      expect(
        fake.updateCalls.single,
        AttendanceUpdateRequest(
          meetingId: 1,
          scheduleId: 20,
          statuses: const {3: AttendanceStatus.late},
        ),
      );
      expect(
        container.read(attendanceUpdateProvider(request)).status,
        AttendanceUpdateStatus.success,
      );
      expect(members.single.status, AttendanceStatus.late);
      expect(fake.listCalls, hasLength(2));
    });

    test('서버가 거절하면 서버 문구로 실패 상태가 되고 현황을 다시 불러온다', () async {
      final fake = _RejectingRepository();
      start(fake);
      await container.read(attendancesProvider(request).future);

      await container
          .read(attendanceUpdateProvider(request).notifier)
          .pick(memberId: 3, status: AttendanceStatus.present);
      await container.read(attendancesProvider(request).future);

      final state = container.read(attendanceUpdateProvider(request));
      expect(state.status, AttendanceUpdateStatus.failure);
      expect(state.errorMessage, '취소된 일정입니다.');
      expect(fake.listCalls, hasLength(2));
    });

    test('저장 중에 다른 칩을 누르면 무시하고 한 번만 저장한다', () async {
      final slow = _SlowRepository();
      start(slow);

      final first = container
          .read(attendanceUpdateProvider(request).notifier)
          .pick(memberId: 3, status: AttendanceStatus.present);
      await container
          .read(attendanceUpdateProvider(request).notifier)
          .pick(memberId: 3, status: AttendanceStatus.absent);
      slow.completer.complete();
      await first;

      expect(slow.updateCalls, hasLength(1));
    });
  });
}
