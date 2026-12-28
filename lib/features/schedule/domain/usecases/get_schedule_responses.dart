import 'package:moamoa/core/usecases/usecase.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses_request.dart';
import 'package:moamoa/features/schedule/domain/repositories/schedule_response_repository.dart';

/// GetScheduleResponses 전용 파라미터입니다.
final class GetScheduleResponsesParams extends Params {
  const GetScheduleResponsesParams({
    required this.meetingId,
    required this.scheduleId,
  });

  final int meetingId;
  final int scheduleId;

  @override
  List<Object?> get props => [meetingId, scheduleId];
}

/// "일정 참석 현황 조회"를 담당합니다.
/// 테스트에서 Fake 로 대체하기 위한 추상 클래스입니다.
abstract class GetScheduleResponses
    extends Usecase<ScheduleResponses, GetScheduleResponsesParams> {}

final class GetScheduleResponsesImpl implements GetScheduleResponses {
  GetScheduleResponsesImpl({
    required ScheduleResponseRepository scheduleResponseRepository,
  }) : _scheduleResponseRepository = scheduleResponseRepository;

  final ScheduleResponseRepository _scheduleResponseRepository;

  @override
  Future<ScheduleResponses> call(GetScheduleResponsesParams params) async {
    return _scheduleResponseRepository.getScheduleResponses(
      ScheduleResponsesRequest(
        meetingId: params.meetingId,
        scheduleId: params.scheduleId,
      ),
    );
  }
}
