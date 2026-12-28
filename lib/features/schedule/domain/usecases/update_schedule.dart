import 'package:moamoa/core/usecases/usecase.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_update_request.dart';
import 'package:moamoa/features/schedule/domain/repositories/schedule_repository.dart';

/// UpdateSchedule 전용 파라미터입니다.
/// 바뀐 필드만 값이 있고, null 인 필드는 바꾸지 않습니다.
/// 설명·장소·준비물은 `''` 이면 비우고, 종료 일시는 [clearEndAt] 이 true 이면 비웁니다. 이때 [endAt] 은 넣지 않습니다.
/// 참석 응답 마감은 [clearResponseDeadlineAt] 이 true 이면 비웁니다. 이때 [responseDeadlineAt] 은 넣지 않습니다.
final class UpdateScheduleParams extends Params {
  const UpdateScheduleParams({
    required this.meetingId,
    required this.scheduleId,
    this.title,
    this.description,
    this.startAt,
    this.endAt,
    this.location,
    this.clearEndAt = false,
    this.preparation,
    this.responseDeadlineAt,
    this.clearResponseDeadlineAt = false,
  }) : assert(!clearEndAt || endAt == null, '종료 일시를 비울 때는 endAt 을 함께 넣지 않습니다.'),
       assert(
         !clearResponseDeadlineAt || responseDeadlineAt == null,
         '참석 응답 마감을 비울 때는 responseDeadlineAt 을 함께 넣지 않습니다.',
       );

  final int meetingId;
  final int scheduleId;
  final String? title;
  final String? description;
  final DateTime? startAt;
  final DateTime? endAt;
  final String? location;
  final bool clearEndAt;
  final String? preparation;
  final DateTime? responseDeadlineAt;
  final bool clearResponseDeadlineAt;

  @override
  List<Object?> get props => [
    meetingId,
    scheduleId,
    title,
    description,
    startAt,
    endAt,
    location,
    clearEndAt,
    preparation,
    responseDeadlineAt,
    clearResponseDeadlineAt,
  ];
}

/// "일정 수정"을 담당합니다.
/// 테스트에서 Fake 로 대체하기 위한 추상 클래스입니다.
abstract class UpdateSchedule extends Usecase<void, UpdateScheduleParams> {}

final class UpdateScheduleImpl implements UpdateSchedule {
  UpdateScheduleImpl({required ScheduleRepository scheduleRepository})
    // ignore: prefer_initializing_formals
    : _scheduleRepository = scheduleRepository;

  final ScheduleRepository _scheduleRepository;

  @override
  Future<void> call(UpdateScheduleParams params) async {
    return _scheduleRepository.updateSchedule(
      ScheduleUpdateRequest(
        meetingId: params.meetingId,
        scheduleId: params.scheduleId,
        title: params.title,
        description: params.description,
        startAt: params.startAt,
        endAt: params.endAt,
        location: params.location,
        clearEndAt: params.clearEndAt,
        preparation: params.preparation,
        responseDeadlineAt: params.responseDeadlineAt,
        clearResponseDeadlineAt: params.clearResponseDeadlineAt,
      ),
    );
  }
}
