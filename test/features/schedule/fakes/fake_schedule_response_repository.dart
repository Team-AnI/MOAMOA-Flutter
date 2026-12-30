import 'package:moamoa/features/schedule/domain/entities/schedule_response_submit_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_summary.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses_request.dart';
import 'package:moamoa/features/schedule/domain/repositories/schedule_response_repository.dart';

/// 테스트용 Fake Repository. mocktail 대신 직접 구현합니다.
class FakeScheduleResponseRepository implements ScheduleResponseRepository {
  FakeScheduleResponseRepository({this.responses = emptyScheduleResponses});

  /// 응답한 구성원이 없는 참석 현황입니다. 참석 응답을 보지 않는 화면 테스트의 기본값입니다.
  static const emptyScheduleResponses = ScheduleResponses(
    summary: ScheduleResponseSummary(
      attendingCount: 0,
      notAttendingCount: 0,
      undecidedCount: 0,
      noResponseCount: 0,
      totalCount: 0,
    ),
    attendingMembers: [],
    notAttendingMembers: [],
    undecidedMembers: [],
    noResponseMembers: [],
  );

  ScheduleResponses responses;
  final List<ScheduleResponsesRequest> listCalls = [];
  final List<ScheduleResponseSubmitRequest> submitCalls = [];

  /// 지정하면 모든 호출이 이 예외를 던집니다.
  Object? error;

  @override
  Future<ScheduleResponses> getScheduleResponses(
    ScheduleResponsesRequest request,
  ) async {
    listCalls.add(request);
    if (error != null) throw error!;
    return responses;
  }

  @override
  Future<void> submitMyResponse(ScheduleResponseSubmitRequest request) async {
    submitCalls.add(request);
    if (error != null) throw error!;
  }
}
