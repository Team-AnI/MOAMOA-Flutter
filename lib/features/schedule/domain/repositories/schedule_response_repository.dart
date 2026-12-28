import 'package:moamoa/features/schedule/domain/entities/schedule_response_submit_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses_request.dart';

/// 일정 참석 응답 저장소입니다. (API 2-6·2-7)
abstract interface class ScheduleResponseRepository {
  /// 일정의 참석 현황과 내 응답, 응답 마감을 돌려줍니다.
  Future<ScheduleResponses> getScheduleResponses(
    ScheduleResponsesRequest request,
  );

  /// 내 참석 여부를 저장합니다. 이미 응답했으면 바꿉니다.
  Future<void> submitMyResponse(ScheduleResponseSubmitRequest request);
}
