import 'package:dio/dio.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/core/errors/dio_exception_mapper.dart';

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

/// DataSource 의 응답을 Entity 로 바꾸고, 실패를 공통 [ApiException] 으로 바꿉니다. (API 명세 2장)
///
/// - 일시는 UTC ISO-8601 문자열로 보냅니다. 서버는 Z·+09:00 표기를 모두 받습니다.
/// - 목록 기간(from, to)은 날짜만 yyyy-MM-dd 로 보냅니다.
/// - 비어 있는 선택 항목(설명·장소)은 만들 때는 보내지 않고, 수정할 때는 null 로 보내 비웁니다.
class ScheduleRepositoryImpl implements ScheduleRepository {
  const ScheduleRepositoryImpl({
    required ScheduleRemoteDataSource scheduleRemoteDataSource,
  }) : _scheduleRemoteDataSource = scheduleRemoteDataSource;

  final ScheduleRemoteDataSource _scheduleRemoteDataSource;

  @override
  Future<CreatedSchedule> createSchedule(ScheduleCreateRequest request) {
    return _guard(() async {
      final response = await _scheduleRemoteDataSource.createSchedule(
        CreateScheduleRequest(
          meetingId: request.meetingId,
          title: request.title,
          description: _textOrNull(request.description),
          startAt: _isoString(request.startAt),
          endAt: request.endAt == null ? null : _isoString(request.endAt!),
          location: _textOrNull(request.location),
        ),
      );
      return CreatedSchedule(
        id: response.id,
        title: response.title,
        startAt: response.startAt,
      );
    });
  }

  @override
  Future<List<Schedule>> getSchedules(ScheduleListRequest request) {
    return _guard(() async {
      final response = await _scheduleRemoteDataSource.fetchSchedules(
        FetchSchedulesRequest(
          meetingId: request.meetingId,
          from: _dateString(request.startDate),
          to: _dateString(request.endDate),
        ),
      );
      return [for (final schedule in response) schedule.toEntity()];
    });
  }

  @override
  Future<Schedule> getSchedule(ScheduleDetailRequest request) {
    return _guard(() async {
      final response = await _scheduleRemoteDataSource.fetchSchedule(
        FetchScheduleRequest(
          meetingId: request.meetingId,
          scheduleId: request.scheduleId,
        ),
      );
      return response.toEntity();
    });
  }

  @override
  Future<void> updateSchedule(ScheduleUpdateRequest request) {
    return _guard(
      () => _scheduleRemoteDataSource.updateSchedule(
        UpdateScheduleRequest(
          meetingId: request.meetingId,
          scheduleId: request.scheduleId,
          body: {
            'title': ?request.title,
            if (request.description case final description?)
              'description': _textOrNull(description),
            if (request.startAt case final startAt?)
              'startAt': _isoString(startAt),
            if (request.clearEndAt)
              'endAt': null
            else if (request.endAt case final endAt?)
              'endAt': _isoString(endAt),
            if (request.location case final location?)
              'location': _textOrNull(location),
          },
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

  String _isoString(DateTime dateTime) => dateTime.toUtc().toIso8601String();

  /// 날짜만 yyyy-MM-dd 로 바꿉니다. 화면이 고른 날짜(기기 시간대)를 그대로 씁니다.
  String _dateString(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// 앞뒤 공백을 지운 값이 비어 있으면 null 입니다.
  String? _textOrNull(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw e.toApiException();
    } on FormatException {
      // 응답은 받았지만 값(일시, 상태)이 예상과 다른 경우
      throw const ApiException(code: ApiErrorCode.unknown);
    } on TypeError {
      // 응답은 받았지만 필드가 없거나 타입이 다른 경우 (fromJson·as 변환 실패)
      throw const ApiException(code: ApiErrorCode.unknown);
    }
  }
}
