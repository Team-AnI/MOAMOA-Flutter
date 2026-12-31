import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_list_request.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_status.dart';
import 'package:moamoa/features/attendance/domain/usecases/update_attendances.dart';

import '../providers/attendance_providers.dart';
import 'attendance_update_state.dart';
import 'attendance_update_status.dart';

/// 출석 저장 ViewModel 입니다. 칩을 누르면 그 구성원의 출석을 바로 저장합니다. (API 6-1)
///
/// 성공하거나 실패해도 출석 현황을 다시 불러오고, 실패하면 서버 문구를 남깁니다.
/// 저장 중에 다른 칩을 누르면 무시합니다(늦게 끝난 응답이 최신 현황을 덮어쓰지 않게).
class AttendanceUpdateViewModel extends Notifier<AttendanceUpdateState> {
  AttendanceUpdateViewModel({required this.request});

  /// 출석을 체크하는 일정
  final AttendanceListRequest request;

  @override
  AttendanceUpdateState build() => const AttendanceUpdateState();

  Future<void> pick({
    required int memberId,
    required AttendanceStatus status,
  }) async {
    if (state.status == AttendanceUpdateStatus.submitting) return;
    state = const AttendanceUpdateState(
      status: AttendanceUpdateStatus.submitting,
    );
    // 저장 중에 화면이 닫혀도 끝난 뒤 현황을 갱신할 수 있게, 끝날 때까지 유지합니다.
    final keepAliveLink = ref.keepAlive();

    AttendanceUpdateState result;
    try {
      await ref.read(updateAttendancesProvider)(
        UpdateAttendancesParams(
          meetingId: request.meetingId,
          scheduleId: request.scheduleId,
          statuses: {memberId: status},
        ),
      );
      result = const AttendanceUpdateState(
        status: AttendanceUpdateStatus.success,
      );
    } catch (error) {
      result = AttendanceUpdateState(
        status: AttendanceUpdateStatus.failure,
        errorMessage: error is AppFailure
            ? error.userMessage
            : const AppFailure.unexpected().userMessage,
      );
    }

    if (!ref.mounted) return; // 저장 중에 container 가 정리된 경우
    // 저장 결과를 먼저 알리고, 출석 현황을 다시 불러온 뒤, 붙잡아 둔 상태를 놓습니다.
    // 다시 불러오는 동안에도 현황 Provider 가 이전 목록을 들고 있어 화면은 목록을 그대로 보여줍니다.
    state = result;
    ref.invalidate(attendancesProvider(request));
    keepAliveLink.close();
  }
}
