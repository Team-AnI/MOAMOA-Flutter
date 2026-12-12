import 'package:flutter/material.dart';

import 'meeting_header.dart';
import 'meeting_tabs.dart';

/// 홈과 공지 목록의 헤더·안전 영역·하단 탐색을 한 곳에서 관리합니다.
class MeetingShell extends StatelessWidget {
  const MeetingShell({
    super.key,
    required this.child,
    required this.isNoticeTab,
    this.meetingId,
  });

  final Widget child;
  final bool isNoticeTab;
  final int? meetingId;

  @override
  Widget build(BuildContext context) => Scaffold(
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
  );
}
