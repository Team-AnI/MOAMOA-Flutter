import 'package:dio/dio.dart';

import '../../../../core/domain/app_failure.dart';
import '../../../../core/network/dio_exception_mapper.dart';
import '../../domain/entities/schedule_response_status.dart';
import '../../domain/entities/schedule_response_submit_request.dart';
import '../../domain/entities/schedule_responses.dart';
import '../../domain/entities/schedule_responses_request.dart';
import '../../domain/repositories/schedule_response_repository.dart';
import '../datasources/schedule_remote_data_source.dart';
import '../models/fetch_schedule_responses_request.dart';
import '../models/schedule_responses_model.dart';
import '../models/submit_my_response_request.dart';

/// 참석 응답 Repository 구현체. 도메인 값을 DataSource 요청으로, 응답 모델을 Entity 로 바꿉니다. (API 2-6·2-7)
///
/// - `DioException` 은 `toAppFailure()` 로 [AppFailure] 로 바꿉니다.
/// - 응답을 받았지만 모델·Entity 로 바꾸지 못하면(필드 타입·값 형식, 모르는 응답 값) [UnexpectedFailure] 입니다.
class ScheduleResponseRepositoryImpl implements ScheduleResponseRepository {
  const ScheduleResponseRepositoryImpl({
    required ScheduleRemoteDataSource scheduleRemoteDataSource,
  }) : _scheduleRemoteDataSource = scheduleRemoteDataSource;

  final ScheduleRemoteDataSource _scheduleRemoteDataSource;

  @override
  Future<ScheduleResponses> getScheduleResponses(
    ScheduleResponsesRequest request,
  ) {
    return _guard(() async {
      final responses = await _scheduleRemoteDataSource.fetchScheduleResponses(
        FetchScheduleResponsesRequest(
          meetingId: request.meetingId,
          scheduleId: request.scheduleId,
        ),
      );
      return responses.toEntity();
    });
  }

  @override
  Future<void> submitMyResponse(ScheduleResponseSubmitRequest request) {
    return _guard(
      () => _scheduleRemoteDataSource.submitMyResponse(
        SubmitMyResponseRequest(
          meetingId: request.meetingId,
          scheduleId: request.scheduleId,
          status: _serverStatus(request.status),
        ),
      ),
    );
  }

  /// 앱의 참석 응답을 서버 값으로 바꿉니다.
  String _serverStatus(ScheduleResponseStatus status) => switch (status) {
    ScheduleResponseStatus.attending => 'ATTENDING',
    ScheduleResponseStatus.notAttending => 'NOT_ATTENDING',
    ScheduleResponseStatus.undecided => 'UNDECIDED',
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
      // 응답은 받았지만 일시 형식이 다르거나 모르는 응답 값이라 바꾸지 못했습니다.
      throw const UnexpectedFailure();
    }
  }
}
