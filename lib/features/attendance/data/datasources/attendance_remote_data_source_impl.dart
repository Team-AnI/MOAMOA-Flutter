import 'package:dio/dio.dart';

import '../../../../core/network/api_response_x.dart';
import '../models/attendance_member_model.dart';
import '../models/fetch_attendances_request.dart';
import '../models/update_attendances_request.dart';
import 'attendance_remote_data_source.dart';

/// 출석 API 를 Dio 로 호출합니다.
///
/// 실패 응답은 Dio 가 던지는 DioException 을 그대로 Repository 로 전달합니다.
/// 공통 응답의 data 는 core 인터셉터가 꺼내 주므로 `response.data` 를 바로 씁니다.
class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  const AttendanceRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  final Dio _dio;

  String _attendancesPath(int meetingId, int scheduleId) =>
      '/v1/meetings/$meetingId/schedules/$scheduleId/attendances';

  @override
  Future<void> updateAttendances(UpdateAttendancesRequest request) async {
    await _dio.patch<Map<String, dynamic>>(
      _attendancesPath(request.meetingId, request.scheduleId),
      data: request.toJson(),
    );
  }

  @override
  Future<List<AttendanceMemberModel>> fetchAttendances(
    FetchAttendancesRequest request,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _attendancesPath(request.meetingId, request.scheduleId),
    );
    final attendances = response.data?['attendances'];
    if (attendances is! List) throw response.badResponse();
    return [
      for (final attendance in attendances)
        AttendanceMemberModel.fromJson(attendance as Map<String, dynamic>),
    ];
  }
}
