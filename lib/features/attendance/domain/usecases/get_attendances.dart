import 'package:moamoa/core/usecases/usecase.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_list_request.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_member.dart';
import 'package:moamoa/features/attendance/domain/repositories/attendance_repository.dart';

/// GetAttendances 전용 파라미터입니다.
final class GetAttendancesParams extends Params {
  const GetAttendancesParams({
    required this.meetingId,
    required this.scheduleId,
  });

  final int meetingId;
  final int scheduleId;

  @override
  List<Object?> get props => [meetingId, scheduleId];
}

/// "일정 출석 현황 조회"를 담당합니다. 구성원 목록(1-7)과 같은 순서로 돌려줍니다.
/// 테스트에서 Fake 로 대체하기 위한 추상 클래스입니다.
abstract class GetAttendances
    extends Usecase<List<AttendanceMember>, GetAttendancesParams> {}

final class GetAttendancesImpl implements GetAttendances {
  GetAttendancesImpl({required AttendanceRepository attendanceRepository})
    : _attendanceRepository = attendanceRepository;

  final AttendanceRepository _attendanceRepository;

  @override
  Future<List<AttendanceMember>> call(GetAttendancesParams params) async {
    return _attendanceRepository.getAttendances(
      AttendanceListRequest(
        meetingId: params.meetingId,
        scheduleId: params.scheduleId,
      ),
    );
  }
}
