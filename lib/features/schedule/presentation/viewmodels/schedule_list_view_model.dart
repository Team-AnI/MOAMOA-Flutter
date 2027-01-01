import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_list_request.dart';
import 'package:moamoa/features/schedule/domain/usecases/get_schedules.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';

/// 기간 내 일정 목록(시작 일시 오름차순)
class ScheduleListViewModel extends AsyncNotifier<List<Schedule>> {
  ScheduleListViewModel({required this.request});

  final ScheduleListRequest request;

  @override
  Future<List<Schedule>> build() => _fetch();

  Future<void> refresh() async {
    // 이미 불러오는 중이면 무시한다. (늦게 끝난 이전 응답이 최신 목록을 덮어쓰는 것을 방지)
    if (state.isLoading) return;
    state = const AsyncLoading();
    final next = await AsyncValue.guard(_fetch);
    // 불러오는 중에 목록 화면을 떠나 결과를 버렸으면(autoDispose) 상태를 쓰지 않는다.
    if (!ref.mounted) return;
    state = next;
  }

  Future<List<Schedule>> _fetch() {
    return ref.read(getSchedulesProvider)(
      GetSchedulesParams(
        meetingId: request.meetingId,
        startDate: request.startDate,
        endDate: request.endDate,
      ),
    );
  }
}
