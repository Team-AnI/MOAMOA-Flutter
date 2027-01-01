import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';

import 'schedule_responder.dart';
import 'schedule_response_status_label.dart';

/// 일정 상세의 참석 응답 영역·버튼에 보여줄 값입니다.
extension ScheduleResponsesDisplayX on ScheduleResponses {
  /// 관리자 화면에서 겹쳐 보여줄 참석자 프로필
  List<ScheduleResponder> get attendees => [
    for (final member in attendingMembers)
      ScheduleResponder(
        userName: member.userName,
        profileColor: member.profileColor,
      ),
  ];

  /// 예: 참석할게요(아직 응답 전), 응답 바꾸기 · 참석(응답한 뒤)
  String get respondButtonLabel => switch (myStatus) {
    null => '참석할게요',
    final status => '응답 바꾸기 · ${status.shortLabel}',
  };

  /// 응답을 바꿀 수 있는 마지막 일시. 마감을 정하지 않았으면 일정 시작 일시입니다. (API 2-6)
  DateTime deadlineFor(Schedule schedule) =>
      responseDeadlineAt ?? schedule.startAt;

  /// 응답할 수 없으면 그 이유, 응답할 수 있으면 null 입니다. (API 2-6 의 422 조건)
  /// [now] 를 주지 않으면 지금 시각으로 봅니다. 테스트에서만 넘깁니다.
  String? blockedReasonFor(Schedule schedule, {DateTime? now}) {
    if (schedule.status == ScheduleStatus.canceled) {
      return '취소된 일정이라 응답할 수 없어요';
    }
    if (!deadlineFor(schedule).isAfter(now ?? DateTime.now())) {
      return '응답 마감이 지났어요';
    }
    return null;
  }
}

/// 참석 응답 영역(참석 현황·응답 버튼)을 보여줄 일정인지.
/// 투표 중인 일정만 시간이 정해지지 않아 빼고, 취소된 일정은 현황을 보여줍니다.
/// 응답할 수 있는지는 따로 [ScheduleResponsesDisplayX.blockedReasonFor] 로 봅니다. (취소·마감이면 버튼을 막음)
extension ScheduleResponseVisibilityX on Schedule {
  bool get showsResponses => status != ScheduleStatus.voting;
}

/// 조회 결과를 응답 버튼에 써도 되는지. 참석 현황과 일정 상세에 씁니다.
/// 다시 불러오는 중이거나 실패했으면 들고 있는 이전 값이 최신이 아니라서(내 응답이나 일정 상태가 바뀌었을 수 있음) false 입니다.
extension ScheduleLoadSettledX<T> on AsyncValue<T> {
  bool get isSettled => hasValue && !isLoading && !hasError;
}
