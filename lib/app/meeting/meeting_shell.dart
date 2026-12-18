import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'meeting_header.dart';
import 'meeting_navigation.dart';
import 'meeting_tab.dart';
import 'meeting_tabs.dart';

/// 기능별 콘텐츠의 공통 헤더·안전 영역·탭과 목록 뒤로가기를 관리합니다.
class MeetingShell extends ConsumerWidget {
  const MeetingShell({
    super.key,
    required this.child,
    required this.selectedTab,
    this.meetingId,
  });

  final Widget child;
  final MeetingTab selectedTab;
  final int? meetingId;

  Future<void> _onPop(BuildContext context, WidgetRef ref, bool didPop) async {
    if (!didPop && selectedTab != MeetingTab.home) {
      await openMeetingHome(context: context, ref: ref, meetingId: meetingId);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopScope<Object?>(
    canPop: selectedTab == MeetingTab.home,
    onPopInvokedWithResult: (didPop, _) => _onPop(context, ref, didPop),
    child: Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            if (selectedTab.showsMeetingHeader)
              MeetingHeader(meetingId: meetingId),
            Expanded(child: child),
            MeetingTabs(meetingId: meetingId, selectedTab: selectedTab),
          ],
        ),
      ),
    ),
  );
}
