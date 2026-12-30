import 'package:dio/dio.dart';

import '../../../../core/domain/app_failure.dart';
import '../../../../core/network/dio_exception_mapper.dart';
import '../../domain/entities/created_schedule.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/entities/schedule_create_request.dart';
import '../../domain/entities/schedule_delete_request.dart';
import '../../domain/entities/schedule_detail_request.dart';
import '../../domain/entities/schedule_list_request.dart';
import '../../domain/entities/schedule_update_request.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../datasources/schedule_remote_data_source.dart';
import '../models/create_schedule_request.dart';
import '../models/delete_schedule_request.dart';
import '../models/fetch_schedule_request.dart';
import '../models/fetch_schedules_request.dart';
import '../models/schedule_model.dart';
import '../models/update_schedule_request.dart';

/// 도메인 요청을 DataSource 요청으로 바꾸고, 응답을 Entity 로, 실패를 [AppFailure] 로 바꿉니다. (API 명세 2장)
///
/// 도메인은 설명·장소가 없으면 빈 문자열로 둡니다. 만들 때는 빈 값을 보내지 않고,
/// 수정할 때는 그대로 넘겨 [UpdateScheduleRequest] 가 서버에 null 을 보내 비웁니다.
class ScheduleRepositoryImpl implements ScheduleRepository {
  const ScheduleRepositoryImpl({
    required ScheduleRemoteDataSource scheduleRemoteDataSource,
  }) : _scheduleRemoteDataSource = scheduleRemoteDataSource;

  final ScheduleRemoteDataSource _scheduleRemoteDataSource;

  /// 생성 응답에는 id 만 쓰고, 제목·시작 일시는 보낸 값을 그대로 돌려줍니다.
  @override
  Future<CreatedSchedule> createSchedule(ScheduleCreateRequest request) {
    return _guard(() async {
      final scheduleId = await _scheduleRemoteDataSource.createSchedule(
        CreateScheduleRequest(
          meetingId: request.meetingId,
          title: request.title,
          description: _nullIfEmpty(request.description),
          startAt: request.startAt,
          endAt: request.endAt,
          location: _nullIfEmpty(request.location),
          // 만들 때는 빈 값을 보내지 않으므로 null 로 바꿔 본문에서 뺍니다. (수정은 '' 를 그대로 넘겨 UpdateScheduleRequest 가 비우기(null)로 보냅니다)
          preparation: _nullIfEmpty(request.preparation),
          responseDeadlineAt: request.responseDeadlineAt,
        ),
      );
      return CreatedSchedule(
        id: scheduleId,
        title: request.title,
        startAt: request.startAt,
      );
    });
  }

  @override
  Future<List<Schedule>> getSchedules(ScheduleListRequest request) {
    return _guard(() async {
      final schedules = await _scheduleRemoteDataSource.fetchSchedules(
        FetchSchedulesRequest(
          meetingId: request.meetingId,
          from: request.startDate,
          to: request.endDate,
        ),
      );
      return [for (final schedule in schedules) schedule.toEntity()];
    });
  }

  @override
  Future<Schedule> getSchedule(ScheduleDetailRequest request) {
    return _guard(() async {
      final schedule = await _scheduleRemoteDataSource.fetchSchedule(
        FetchScheduleRequest(
          meetingId: request.meetingId,
          scheduleId: request.scheduleId,
        ),
      );
      return schedule.toEntity();
    });
  }

  @override
  Future<void> updateSchedule(ScheduleUpdateRequest request) {
    return _guard(
      () => _scheduleRemoteDataSource.updateSchedule(
        UpdateScheduleRequest(
          meetingId: request.meetingId,
          scheduleId: request.scheduleId,
          title: request.title,
          description: request.description,
          startAt: request.startAt,
          endAt: request.endAt,
          location: request.location,
          clearEndAt: request.clearEndAt,
          // '' 이면 UpdateScheduleRequest.toJson 이 null 로 보내 준비물을 비웁니다. (만들 때와 달리 빈 값에 뜻이 있습니다)
          preparation: request.preparation,
          responseDeadlineAt: request.responseDeadlineAt,
          clearResponseDeadlineAt: request.clearResponseDeadlineAt,
        ),
      ),
    );
  }

  @override
  Future<void> deleteSchedule(ScheduleDeleteRequest request) {
    return _guard(
      () => _scheduleRemoteDataSource.deleteSchedule(
        DeleteScheduleRequest(
          meetingId: request.meetingId,
          scheduleId: request.scheduleId,
        ),
      ),
    );
  }

  String? _nullIfEmpty(String? text) =>
      text == null || text.isEmpty ? null : text;

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw e.toAppFailure();
    } on TypeError {
      // 응답은 받았지만 필드가 없거나 타입이 달라 모델로 바꾸지 못했습니다.
      throw const UnexpectedFailure();
    } on FormatException {
      // 응답은 받았지만 일시 형식이 달라 모델로 바꾸지 못했습니다.
      throw const UnexpectedFailure();
    }
  }
}
