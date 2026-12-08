import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

import 'settlement_record_tile.dart';

/// 회비 탭의 본문입니다. SafeArea·하단 탭은 기존 앱의 화면이 제공합니다.
///
/// 정렬·선택·권한·비동기 상태는 이 뷰를 사용하는 쪽의 책임입니다.
/// 완료된 표시 값과 콜백만 받으며 API·Provider·라우터에 의존하지 않습니다.
/// 조회 대기/실패에는 호출자가 기존 공통 로딩·오류 위젯을 사용합니다.
class SettlementListView extends StatelessWidget {
  const SettlementListView({
    super.key,
    required this.recordsTitle,
    required this.records,
    this.summary,
    this.notice,
    this.onShowAll,
    this.emptyState,
  });

  final String recordsTitle;
  final List<SettlementRecordTile> records;
  final Widget? summary;
  final Widget? notice;
  final VoidCallback? onShowAll;

  /// 목록이 비었을 때 표시할 안내입니다. 문구·동작은 호출자가 결정합니다.
  final Widget? emptyState;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      children: [
        Text('회비', style: MoaText.titleXl),
        const SizedBox(height: 16),
        ?summary,
        if (notice case final widget?)
          Padding(padding: const EdgeInsets.only(top: 12), child: widget),
        Padding(
          padding: const EdgeInsets.only(top: 28, bottom: 12),
          child: Row(
            spacing: 12,
            children: [
              Expanded(child: Text(recordsTitle, style: MoaText.titleM)),
              TextButton(
                onPressed: onShowAll,
                style: TextButton.styleFrom(
                  foregroundColor: MoaColors.textSecondary,
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 2,
                  children: [
                    Text('전체', style: MoaText.sub),
                    SvgPicture.asset(
                      'assets/group/settlement_caret_right.svg',
                      width: 14,
                      height: 14,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (records.isEmpty)
          emptyState ?? const SizedBox.shrink()
        else
          Material(
            color: MoaColors.fill,
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (var i = 0; i < records.length; i++) ...[
                    if (i != 0)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: MoaColors.page,
                        ),
                      ),
                    records[i],
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// 관리자 화면의 다음 일정 안내입니다. 알림 예약·발송은 이 위젯이 하지 않습니다.
class UpcomingSettlementNotice extends StatelessWidget {
  const UpcomingSettlementNotice({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MoaColors.accentTint,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        spacing: 12,
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: SvgPicture.asset(
                'assets/group/settlement_bell_ringing.svg',
                width: 20,
                height: 20,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(title, style: MoaText.bodyStrong),
                Text(description, style: MoaText.sub),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
