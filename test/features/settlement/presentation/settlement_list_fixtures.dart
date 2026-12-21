import 'package:flutter/material.dart';
import 'package:moamoa/features/settlement/presentation/widgets/admin_settlement_summary.dart';
import 'package:moamoa/features/settlement/presentation/widgets/member_settlement_summary.dart';
import 'package:moamoa/features/settlement/presentation/widgets/settlement_list_view.dart';
import 'package:moamoa/features/settlement/presentation/widgets/settlement_record_icon.dart';
import 'package:moamoa/features/settlement/presentation/widgets/settlement_record_tile.dart';
import 'package:moamoa/features/settlement/presentation/widgets/upcoming_settlement_notice.dart';

void _noop() {}

Widget memberList({
  VoidCallback? onPay = _noop,
  VoidCallback? onHistory = _noop,
  VoidCallback? onFirstRecord = _noop,
}) {
  return SettlementListView(
    recordsTitle: '내 정산 기록',
    onShowAll: onHistory,
    summary: MemberSettlementSummary(
      amountLabel: '15,000원',
      description: '9월 스터디 회식 · 9월 16일까지',
      statusLabel: '미납',
      onPay: onPay,
    ),
    records: [
      SettlementRecordTile(
        title: '9월 스터디 회식',
        subtitle: '15,000원 · 9월 16일까지',
        icon: SettlementRecordIcon.receipt,
        statusLabel: '미납',
        highlighted: true,
        onTap: onFirstRecord,
      ),
      const SettlementRecordTile(
        title: '8월 정기 모임',
        subtitle: '10,000원 · 8월 21일 확인',
        icon: SettlementRecordIcon.calendar,
        statusLabel: '완납',
      ),
      const SettlementRecordTile(
        title: '여름 MT',
        subtitle: '40,000원 · 7월 28일 확인',
        icon: SettlementRecordIcon.tent,
        statusLabel: '완납',
      ),
    ],
  );
}

Widget adminList({VoidCallback? onOpen = _noop}) {
  return SettlementListView(
    recordsTitle: '완료된 정산',
    onShowAll: _noop,
    summary: AdminSettlementSummary(
      title: '9월 스터디 회식',
      paidCountLabel: '4',
      pendingCountLabel: '2',
      unpaidCountLabel: '2',
      onOpen: onOpen,
    ),
    notice: const UpcomingSettlementNotice(
      title: '9월 정기 모임',
      description: '9월 16일 모임이 끝나면 정산 알림이 가요',
    ),
    records: const [
      SettlementRecordTile(
        title: '8월 정기 모임',
        subtitle: '8월 19일 · 80,000원 · 8명',
        icon: SettlementRecordIcon.calendar,
        statusLabel: '완료',
      ),
      SettlementRecordTile(
        title: '여름 MT',
        subtitle: '7월 26일 · 360,000원 · 9명',
        icon: SettlementRecordIcon.tent,
        statusLabel: '완료',
      ),
    ],
  );
}
