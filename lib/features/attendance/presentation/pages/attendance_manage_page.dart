import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/core/utils/moa_snack_bar.dart';
import 'package:moamoa/core/widgets/moa_app_bar.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_list_request.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:moamoa/features/schedule/presentation/schedule_id.dart';

import '../attendance_member_item.dart';
import '../attendance_schedule_label.dart';
import '../providers/attendance_providers.dart';
import '../viewmodels/attendance_update_status.dart';
import '../widgets/attendance_manage_view.dart';

/// 관리자가 일정의 출석을 체크하는 화면입니다. [AttendanceManageView] 를 출석 현황·저장 Provider 와 잇습니다.
///
/// - 일정 이름·날짜는 일정 상세(2-3)에서, 구성원별 출석은 출석 현황(6-2)에서 받습니다.
/// - 칩을 누르면 그 구성원의 출석을 바로 저장하고(6-1) 현황을 다시 불러옵니다. 실패하면 서버 문구를 하단 안내로 보여줍니다.
/// - 둘 중 하나라도 불러오는 중이면 로딩 표시, 실패하면 안내와 다시 시도 버튼을 보여줍니다.
///
/// [meetingId]·[scheduleId] 는 라우트(`…/schedules/:scheduleId/attendances`)에서 전달됩니다.
class AttendanceManagePage extends ConsumerWidget {
  const AttendanceManagePage({
    super.key,
    required this.meetingId,
    required this.scheduleId,
  });

  final int meetingId;
  final int scheduleId;

  AttendanceListRequest get _request =>
      AttendanceListRequest(meetingId: meetingId, scheduleId: scheduleId);

  ScheduleId get _detailId =>
      ScheduleId(meetingId: meetingId, scheduleId: scheduleId);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(attendanceUpdateProvider(_request), (_, next) {
      if (next.status == AttendanceUpdateStatus.failure) {
        showMoaSnackBar(
          context,
          message:
              next.errorMessage ?? const AppFailure.unexpected().userMessage,
        );
      }
    });
    final schedule = ref.watch(scheduleDetailProvider(_detailId));
    final attendances = ref.watch(attendancesProvider(_request));

    // 실패를 값보다 먼저 봅니다. 저장 뒤 다시 불러오기가 실패하면 이전 목록도 남아 있어서,
    // 값을 먼저 보면 지난 출석 상태만 보이고 다시 시도할 방법이 없습니다. 다시 불러오는 동안은 이전 목록을 보여줍니다.
    return switch ((schedule, attendances)) {
      (AsyncValue(hasError: true, isLoading: false), _) ||
      (_, AsyncValue(hasError: true, isLoading: false)) => _Message(
        onRetry: () {
          ref.invalidate(scheduleDetailProvider(_detailId));
          ref.invalidate(attendancesProvider(_request));
        },
      ),
      (AsyncValue(value: final loaded?), AsyncValue(value: final members?)) =>
        AttendanceManageView(
          scheduleTitle: loaded.title,
          scheduleDateLabel: loaded.startAt.toLocal().attendanceDateLabel,
          members: [for (final member in members) member.item],
          // 저장 뒤 현황을 다시 불러오는 동안에는 화면이 이전 상태라, 같은 칩을 또 눌러 다시 저장하지 않게 무시합니다.
          onStatusPicked: (member, status) {
            if (attendances.isLoading) return;
            ref
                .read(attendanceUpdateProvider(_request).notifier)
                .pick(memberId: member.memberId, status: status);
          },
        ),
      _ => Scaffold(
        backgroundColor: MoaColors.page,
        appBar: MoaAppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

/// 일정이나 출석 현황을 불러오지 못했을 때의 안내와 다시 시도 버튼입니다.
/// 둘 중 무엇이 실패해도 맞도록 "출석 정보" 로 안내하고, 다시 시도하면 둘 다 다시 불러옵니다.
class _Message extends StatelessWidget {
  const _Message({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoaColors.page,
      appBar: MoaAppBar(),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '출석 정보를 불러오지 못했어요',
              style: MoaText.body.copyWith(color: MoaColors.textTertiary),
            ),
            TextButton(onPressed: onRetry, child: const Text('다시 시도')),
          ],
        ),
      ),
    );
  }
}
