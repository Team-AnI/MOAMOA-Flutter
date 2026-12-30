import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/core/network/dio_provider.dart';
import 'package:moamoa/features/attendance/data/datasources/attendance_remote_data_source.dart';
import 'package:moamoa/features/attendance/data/datasources/attendance_remote_data_source_impl.dart';
import 'package:moamoa/features/attendance/data/repositories/attendance_repository_impl.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_list_request.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_member.dart';
import 'package:moamoa/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:moamoa/features/attendance/domain/usecases/get_attendances.dart';
import 'package:moamoa/features/attendance/domain/usecases/update_attendances.dart';
import 'package:moamoa/features/attendance/presentation/viewmodels/attendance_update_state.dart';
import 'package:moamoa/features/attendance/presentation/viewmodels/attendance_update_view_model.dart';

final attendanceRemoteDataSourceProvider = Provider<AttendanceRemoteDataSource>(
  (ref) => AttendanceRemoteDataSourceImpl(dio: ref.watch(dioProvider)),
);

final attendanceRepositoryProvider = Provider<AttendanceRepository>(
  (ref) => AttendanceRepositoryImpl(
    attendanceRemoteDataSource: ref.watch(attendanceRemoteDataSourceProvider),
  ),
);

final getAttendancesProvider = Provider<GetAttendances>(
  (ref) => GetAttendancesImpl(
    attendanceRepository: ref.watch(attendanceRepositoryProvider),
  ),
);

final updateAttendancesProvider = Provider<UpdateAttendances>(
  (ref) => UpdateAttendancesImpl(
    attendanceRepository: ref.watch(attendanceRepositoryProvider),
  ),
);

/// 일정의 출석 현황(API 6-2). 응답을 그대로 보여주므로 FutureProvider 로 둡니다.
/// autoDispose: 출석 관리 화면을 닫으면 버려, 다시 열면 최신 현황을 받습니다.
final attendancesProvider = FutureProvider.autoDispose
    .family<List<AttendanceMember>, AttendanceListRequest>(
      (ref, request) => ref.watch(getAttendancesProvider)(
        GetAttendancesParams(
          meetingId: request.meetingId,
          scheduleId: request.scheduleId,
        ),
      ),
    );

/// 출석 저장(API 6-1). 조회와 따로 둔 동작 Provider 입니다.
final attendanceUpdateProvider = NotifierProvider.autoDispose
    .family<
      AttendanceUpdateViewModel,
      AttendanceUpdateState,
      AttendanceListRequest
    >((request) => AttendanceUpdateViewModel(request: request));
