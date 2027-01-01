import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/core/network/dio_provider.dart';
import 'package:moamoa/features/schedule/data/datasources/schedule_remote_data_source.dart';
import 'package:moamoa/features/schedule/data/datasources/schedule_remote_data_source_impl.dart';
import 'package:moamoa/features/schedule/data/repositories/schedule_repository_impl.dart';
import 'package:moamoa/features/schedule/data/repositories/schedule_response_repository_impl.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_list_request.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_responses.dart';
import 'package:moamoa/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:moamoa/features/schedule/domain/repositories/schedule_response_repository.dart';
import 'package:moamoa/features/schedule/domain/usecases/create_schedule.dart';
import 'package:moamoa/features/schedule/domain/usecases/delete_schedule.dart';
import 'package:moamoa/features/schedule/domain/usecases/get_schedule.dart';
import 'package:moamoa/features/schedule/domain/usecases/get_schedule_responses.dart';
import 'package:moamoa/features/schedule/domain/usecases/get_schedules.dart';
import 'package:moamoa/features/schedule/domain/usecases/submit_my_response.dart';
import 'package:moamoa/features/schedule/domain/usecases/update_schedule.dart';
import 'package:moamoa/features/schedule/presentation/schedule_id.dart';
import 'package:moamoa/features/schedule/presentation/viewmodels/schedule_calendar_state.dart';
import 'package:moamoa/features/schedule/presentation/viewmodels/schedule_calendar_view_model.dart';
import 'package:moamoa/features/schedule/presentation/viewmodels/schedule_create_state.dart';
import 'package:moamoa/features/schedule/presentation/viewmodels/schedule_create_view_model.dart';
import 'package:moamoa/features/schedule/presentation/viewmodels/schedule_delete_state.dart';
import 'package:moamoa/features/schedule/presentation/viewmodels/schedule_delete_view_model.dart';
import 'package:moamoa/features/schedule/presentation/viewmodels/schedule_detail_view_model.dart';
import 'package:moamoa/features/schedule/presentation/viewmodels/schedule_edit_state.dart';
import 'package:moamoa/features/schedule/presentation/viewmodels/schedule_edit_view_model.dart';
import 'package:moamoa/features/schedule/presentation/viewmodels/schedule_list_view_model.dart';
import 'package:moamoa/features/schedule/presentation/viewmodels/schedule_response_submit_state.dart';
import 'package:moamoa/features/schedule/presentation/viewmodels/schedule_response_submit_view_model.dart';

final scheduleRemoteDataSourceProvider = Provider<ScheduleRemoteDataSource>(
  (ref) => ScheduleRemoteDataSourceImpl(dio: ref.watch(dioProvider)),
);

final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => ScheduleRepositoryImpl(
    scheduleRemoteDataSource: ref.watch(scheduleRemoteDataSourceProvider),
  ),
);

final createScheduleProvider = Provider<CreateSchedule>(
  (ref) => CreateScheduleImpl(
    scheduleRepository: ref.watch(scheduleRepositoryProvider),
  ),
);

final getSchedulesProvider = Provider<GetSchedules>(
  (ref) => GetSchedulesImpl(
    scheduleRepository: ref.watch(scheduleRepositoryProvider),
  ),
);

final getScheduleProvider = Provider<GetSchedule>(
  (ref) => GetScheduleImpl(
    scheduleRepository: ref.watch(scheduleRepositoryProvider),
  ),
);

final updateScheduleProvider = Provider<UpdateSchedule>(
  (ref) => UpdateScheduleImpl(
    scheduleRepository: ref.watch(scheduleRepositoryProvider),
  ),
);

final deleteScheduleProvider = Provider<DeleteSchedule>(
  (ref) => DeleteScheduleImpl(
    scheduleRepository: ref.watch(scheduleRepositoryProvider),
  ),
);

/// autoDispose: 목록 화면(그 달)을 떠나면 결과를 버려, 조회가 한 번 실패해도 다시 열면 새로 요청합니다.
/// 성공한 결과도 함께 버려서, 캘린더에서 다른 달로 갔다가 돌아오면 그 달을 다시 요청합니다.
/// (그 사이 바뀐 일정을 보여주는 쪽을 택했습니다)
final scheduleListProvider = AsyncNotifierProvider.autoDispose
    .family<ScheduleListViewModel, List<Schedule>, ScheduleListRequest>(
      (request) => ScheduleListViewModel(request: request),
    );

/// autoDispose: 상세·수정 화면을 모두 닫으면 결과를 버려, 조회가 한 번 실패해도 다시 열면 새로 요청합니다.
final scheduleDetailProvider = AsyncNotifierProvider.autoDispose
    .family<ScheduleDetailViewModel, Schedule, ScheduleId>(
      (id) => ScheduleDetailViewModel(id: id),
    );

/// 인자는 일정을 만들 모임의 id 입니다.
/// autoDispose: 화면을 닫으면 이전 제출 결과(성공 id, 오류)가 남지 않게 초기화합니다.
final scheduleCreateProvider = NotifierProvider.autoDispose
    .family<ScheduleCreateViewModel, ScheduleCreateState, int>(
      (meetingId) => ScheduleCreateViewModel(meetingId: meetingId),
    );

/// 인자는 수정할 일정입니다.
/// autoDispose: 화면을 닫으면 이전 제출 결과(성공, 오류)가 남지 않게 초기화합니다.
final scheduleEditProvider = NotifierProvider.autoDispose
    .family<ScheduleEditViewModel, ScheduleEditState, ScheduleId>(
      (id) => ScheduleEditViewModel(id: id),
    );

/// 인자는 취소할 일정입니다.
/// autoDispose: 화면을 닫으면 이전 요청 결과(성공, 오류)가 남지 않게 초기화합니다.
final scheduleDeleteProvider = NotifierProvider.autoDispose
    .family<ScheduleDeleteViewModel, ScheduleDeleteState, ScheduleId>(
      (id) => ScheduleDeleteViewModel(id: id),
    );

/// 캘린더 탭의 월/선택 날짜. 목록 페이지가 구독을 유지하므로 탭을 오가도 값이 남습니다.
final scheduleCalendarProvider =
    NotifierProvider.autoDispose<
      ScheduleCalendarViewModel,
      ScheduleCalendarState
    >(ScheduleCalendarViewModel.new);

final scheduleResponseRepositoryProvider = Provider<ScheduleResponseRepository>(
  (ref) => ScheduleResponseRepositoryImpl(
    scheduleRemoteDataSource: ref.watch(scheduleRemoteDataSourceProvider),
  ),
);

final getScheduleResponsesProvider = Provider<GetScheduleResponses>(
  (ref) => GetScheduleResponsesImpl(
    scheduleResponseRepository: ref.watch(scheduleResponseRepositoryProvider),
  ),
);

final submitMyResponseProvider = Provider<SubmitMyResponse>(
  (ref) => SubmitMyResponseImpl(
    scheduleResponseRepository: ref.watch(scheduleResponseRepositoryProvider),
  ),
);

/// 일정의 참석 현황(API 2-7). 응답을 그대로 보여주므로 FutureProvider 로 둡니다.
/// autoDispose: 상세 화면을 닫으면 버려, 다시 열면 최신 현황을 받습니다.
final scheduleResponsesProvider = FutureProvider.autoDispose
    .family<ScheduleResponses, ScheduleId>(
      (ref, id) => ref.watch(getScheduleResponsesProvider)(
        GetScheduleResponsesParams(
          meetingId: id.meetingId,
          scheduleId: id.scheduleId,
        ),
      ),
    );

/// 내 참석 응답 보내기(API 2-6). 조회와 따로 둔 동작 Provider 입니다.
final scheduleResponseSubmitProvider = NotifierProvider.autoDispose
    .family<
      ScheduleResponseSubmitViewModel,
      ScheduleResponseSubmitState,
      ScheduleId
    >((id) => ScheduleResponseSubmitViewModel(id: id));
