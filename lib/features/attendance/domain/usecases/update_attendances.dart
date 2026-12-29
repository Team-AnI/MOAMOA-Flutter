import 'package:moamoa/core/usecases/usecase.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_status.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_update_request.dart';
import 'package:moamoa/features/attendance/domain/repositories/attendance_repository.dart';

/// UpdateAttendances 전용 파라미터입니다.
/// [statuses] 는 memberId 별 출석 상태이고 1명 이상이어야 합니다.
final class UpdateAttendancesParams extends Params {
  UpdateAttendancesParams({
    required this.meetingId,
    required this.scheduleId,
    required this.statuses,
  }) : assert(statuses.isNotEmpty, '출석은 1명 이상 담아야 합니다.');

  final int meetingId;
  final int scheduleId;
  final Map<int, AttendanceStatus> statuses;

  @override
  List<Object?> get props => [meetingId, scheduleId, statuses];
}

/// "출석 처리"를 담당합니다. 담은 구성원의 출석만 저장하거나 수정합니다.
/// 테스트에서 Fake 로 대체하기 위한 추상 클래스입니다.
abstract class UpdateAttendances
    extends Usecase<void, UpdateAttendancesParams> {}

final class UpdateAttendancesImpl implements UpdateAttendances {
  UpdateAttendancesImpl({required AttendanceRepository attendanceRepository})
    : _attendanceRepository = attendanceRepository;

  final AttendanceRepository _attendanceRepository;

  @override
  Future<void> call(UpdateAttendancesParams params) async {
    return _attendanceRepository.updateAttendances(
      AttendanceUpdateRequest(
        meetingId: params.meetingId,
        scheduleId: params.scheduleId,
        statuses: params.statuses,
      ),
    );
  }
}
