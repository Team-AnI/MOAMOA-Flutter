import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/moa_snack_bar.dart';
import '../../features/group/presentation/providers/group_providers.dart';
import '../../features/group/presentation/viewmodels/group_state.dart';

/// 주소에 해당하는 모임을 선택한 뒤 홈으로 이동합니다.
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
      selected = await ref.read(groupProvider.notifier).selectGroup(id);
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
      showMoaSnackBar(context, message: '모임 정보를 불러오지 못했어요. 다시 시도해주세요.');
      return;
    }
  }
  if (context.mounted) router.go('/groups/home');
}
