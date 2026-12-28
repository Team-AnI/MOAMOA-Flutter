import 'package:moamoa/features/attendance/domain/entities/attendance_list_request.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_member.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_update_request.dart';
import 'package:moamoa/features/attendance/domain/repositories/attendance_repository.dart';

/// 테스트용 Fake Repository. mocktail 대신 직접 구현합니다.
class FakeAttendanceRepository implements AttendanceRepository {
  List<AttendanceMember> attendances = [];
  final List<AttendanceListRequest> listCalls = [];
  final List<AttendanceUpdateRequest> updateCalls = [];

  /// 지정하면 모든 호출이 이 예외를 던집니다.
  Object? error;

  @override
  Future<List<AttendanceMember>> getAttendances(
    AttendanceListRequest request,
  ) async {
    listCalls.add(request);
    if (error != null) throw error!;
    return attendances;
  }

  @override
  Future<void> updateAttendances(AttendanceUpdateRequest request) async {
    updateCalls.add(request);
    if (error != null) throw error!;
  }
}
