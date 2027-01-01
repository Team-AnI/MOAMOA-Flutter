import 'package:dio/dio.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/network/dio_exception_mapper.dart';

import '../../domain/entities/attendance_list_request.dart';
import '../../domain/entities/attendance_member.dart';
import '../../domain/entities/attendance_status.dart';
import '../../domain/entities/attendance_update_request.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_remote_data_source.dart';
import '../models/attendance_member_model.dart';
import '../models/attendance_update.dart';
import '../models/fetch_attendances_request.dart';
import '../models/update_attendances_request.dart';

/// 출석 Repository 구현체. 도메인 값을 DataSource 요청으로, 응답 모델을 Entity 로 바꿉니다. (API 6-1·6-2)
///
/// - `DioException` 은 `toAppFailure()` 로 [AppFailure] 로 바꿉니다.
/// - 응답을 받았지만 모델·Entity 로 바꾸지 못하면(필드 타입, 모르는 출석 상태) [UnexpectedFailure] 입니다.
class AttendanceRepositoryImpl implements AttendanceRepository {
  const AttendanceRepositoryImpl({
    required AttendanceRemoteDataSource attendanceRemoteDataSource,
  }) : _attendanceRemoteDataSource = attendanceRemoteDataSource;

  final AttendanceRemoteDataSource _attendanceRemoteDataSource;

  @override
  Future<List<AttendanceMember>> getAttendances(AttendanceListRequest request) {
    return _guard(() async {
      final members = await _attendanceRemoteDataSource.fetchAttendances(
        FetchAttendancesRequest(
          meetingId: request.meetingId,
          scheduleId: request.scheduleId,
        ),
      );
      return [for (final member in members) member.toEntity()];
    });
  }

  @override
  Future<void> updateAttendances(AttendanceUpdateRequest request) {
    return _guard(
      () => _attendanceRemoteDataSource.updateAttendances(
        UpdateAttendancesRequest(
          meetingId: request.meetingId,
          scheduleId: request.scheduleId,
          attendances: [
            for (final MapEntry(key: memberId, value: status)
                in request.statuses.entries)
              AttendanceUpdate(
                memberId: memberId,
                status: _serverStatus(status),
              ),
          ],
        ),
      ),
    );
  }

  /// 앱의 출석 상태를 서버 값으로 바꿉니다.
  String _serverStatus(AttendanceStatus status) => switch (status) {
    AttendanceStatus.present => 'PRESENT',
    AttendanceStatus.late => 'LATE',
    AttendanceStatus.absent => 'ABSENT',
  };

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw e.toAppFailure();
    } on TypeError {
      // 응답은 받았지만 필드가 없거나 타입이 달라 모델로 바꾸지 못했습니다.
      throw const UnexpectedFailure();
    } on FormatException {
      // 응답은 받았지만 모르는 출석 상태라 바꾸지 못했습니다.
      throw const UnexpectedFailure();
    }
  }
}
