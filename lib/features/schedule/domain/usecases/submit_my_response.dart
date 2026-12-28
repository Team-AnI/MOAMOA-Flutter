import 'package:moamoa/core/usecases/usecase.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_submit_request.dart';
import 'package:moamoa/features/schedule/domain/repositories/schedule_response_repository.dart';

/// SubmitMyResponse 전용 파라미터입니다.
final class SubmitMyResponseParams extends Params {
  const SubmitMyResponseParams({
    required this.meetingId,
    required this.scheduleId,
    required this.status,
  });

  final int meetingId;
  final int scheduleId;
  final ScheduleResponseStatus status;

  @override
  List<Object?> get props => [meetingId, scheduleId, status];
}

/// "내 참석 응답"을 담당합니다. 이미 응답했으면 바꿉니다.
/// 테스트에서 Fake 로 대체하기 위한 추상 클래스입니다.
abstract class SubmitMyResponse extends Usecase<void, SubmitMyResponseParams> {}

final class SubmitMyResponseImpl implements SubmitMyResponse {
  SubmitMyResponseImpl({
    required ScheduleResponseRepository scheduleResponseRepository,
  }) : _scheduleResponseRepository = scheduleResponseRepository;

  final ScheduleResponseRepository _scheduleResponseRepository;

  @override
  Future<void> call(SubmitMyResponseParams params) async {
    return _scheduleResponseRepository.submitMyResponse(
      ScheduleResponseSubmitRequest(
        meetingId: params.meetingId,
        scheduleId: params.scheduleId,
        status: params.status,
      ),
    );
  }
}
