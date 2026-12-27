import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/moa_snack_bar.dart';
import '../../features/group/presentation/providers/group_providers.dart';
import '../../features/group/presentation/viewmodels/group_state.dart';

/// 주소에 해당하는 모임의 홈을 열고, 선택에 실패하면 내 모임 목록으로 복귀합니다.
Future<void> openMeetingHome({
  required BuildContext context,
  required WidgetRef ref,
  required int? meetingId,
}) async {
  final state = ref.read(groupProvider);
  if (state.isBusy) return;
  final id = meetingId ?? state.currentGroup?.group.id;
  final router = GoRouter.of(context);
  final sourceUri = router.routeInformationProvider.value.uri;
  if (id == null) {
    router.go('/groups');
    return;
  }
  if (state.currentGroup?.group.id != id) {
    var selected = false;
    try {
      selected = await ref
          .read(groupProvider.notifier)
          .selectGroup(id, reportFailureInState: false);
    } on Error catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          context: ErrorDescription('모임 홈으로 이동할 모임을 선택하는 중'),
        ),
      );
    }
    if (!context.mounted ||
        router.routeInformationProvider.value.uri != sourceUri) {
      return;
    }
    if (!selected) {
      showMoaSnackBar(context, message: '모임 정보를 불러오지 못해 내 모임 목록으로 이동했어요.');
      router.go('/groups');
      return;
    }
  }
  if (context.mounted) router.go('/groups/home');
}
