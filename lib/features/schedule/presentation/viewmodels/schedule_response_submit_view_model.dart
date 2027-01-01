import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';
import 'package:moamoa/features/schedule/domain/usecases/submit_my_response.dart';

import '../providers/schedule_providers.dart';
import '../schedule_id.dart';
import 'schedule_response_submit_state.dart';
import 'schedule_response_submit_status.dart';

/// 내 참석 응답 보내기 ViewModel 입니다. [id] 일정에 고른 답을 보내고 과정을 [ScheduleResponseSubmitState] 로 알립니다.
///
/// 성공하거나 실패해도 참석 현황을 다시 불러옵니다. 실패하면(마감이 지났거나 일정이 바뀐 경우 등) 서버 문구를 남기고,
/// 일정이 바뀌어 거절(422)됐으면 일정 상세도 다시 불러옵니다.
class ScheduleResponseSubmitViewModel
    extends Notifier<ScheduleResponseSubmitState> {
  ScheduleResponseSubmitViewModel({required this.id});

  final ScheduleId id;

  @override
  ScheduleResponseSubmitState build() => const ScheduleResponseSubmitState();

  Future<void> submit(ScheduleResponseStatus status) async {
    if (state.status == ScheduleResponseSubmitStatus.submitting) return;
    state = const ScheduleResponseSubmitState(
      status: ScheduleResponseSubmitStatus.submitting,
    );
    // 보내는 중에 화면이 닫혀도 끝난 뒤 현황을 갱신할 수 있게, 끝날 때까지 유지합니다.
    final keepAliveLink = ref.keepAlive();

    ScheduleResponseSubmitState result;
    // 422 는 보는 사이 일정이 취소됐거나 마감이 바뀌어 거절된 경우입니다. (API 2-6)
    var scheduleChanged = false;
    try {
      await ref.read(submitMyResponseProvider)(
        SubmitMyResponseParams(
          meetingId: id.meetingId,
          scheduleId: id.scheduleId,
          status: status,
        ),
      );
      result = const ScheduleResponseSubmitState(
        status: ScheduleResponseSubmitStatus.success,
      );
    } catch (error) {
      scheduleChanged = error is UnprocessableFailure;
      result = ScheduleResponseSubmitState(
        status: ScheduleResponseSubmitStatus.failure,
        errorMessage: error is AppFailure
            ? error.userMessage
            : const AppFailure.unexpected().userMessage,
      );
    }

    if (!ref.mounted) return; // 보내는 중에 container 가 정리된 경우
    // 보낸 결과를 먼저 알리고, 참석 현황을 다시 불러온 뒤, 붙잡아 둔 상태를 놓습니다.
    state = result;
    ref.invalidate(scheduleResponsesProvider(id));
    // 일정이 바뀌어 거절됐으면 일정 상세도 다시 불러와 취소·마감이 버튼에 반영되게 합니다.
    if (scheduleChanged) ref.invalidate(scheduleDetailProvider(id));
    keepAliveLink.close();
  }
}
