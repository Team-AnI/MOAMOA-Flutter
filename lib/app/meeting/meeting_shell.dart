import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'meeting_header.dart';
import 'meeting_navigation.dart';
import 'meeting_tabs.dart';

/// 기능별 콘텐츠의 공통 헤더·안전 영역·탭과 목록 뒤로가기를 관리합니다.
class MeetingShell extends ConsumerWidget {
  const MeetingShell({
    super.key,
    required this.child,
    required this.isNoticeTab,
    this.meetingId,
  });

  final Widget child;
  final bool isNoticeTab;
  final int? meetingId;

  void _onPop(BuildContext context, WidgetRef ref, bool didPop) {
    if (!didPop && isNoticeTab) {
      openMeetingHome(context: context, ref: ref, meetingId: meetingId);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopScope<Object?>(
    canPop: !isNoticeTab,
    onPopInvokedWithResult: (didPop, _) => _onPop(context, ref, didPop),
    child: Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            MeetingHeader(meetingId: meetingId),
            Expanded(child: child),
            MeetingTabs(meetingId: meetingId, isNoticeTab: isNoticeTab),
          ],
        ),
      ),
    ),
  );
}
