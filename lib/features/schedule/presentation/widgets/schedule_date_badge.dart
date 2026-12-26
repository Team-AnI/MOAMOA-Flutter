import 'package:flutter/material.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

/// 일정 카드와 상세 화면 왼쪽의 날짜 배지입니다. 위에 월(`10월`), 아래에 일(`11`)을 보여줍니다.
/// 투표 중([isVoting])이면 일 대신 "투표"를 보여줍니다.
///
/// 기본 크기에서는 Figma 60×64 를 지키고, 글자를 키우면 높이만 내용만큼 늘어납니다.
class ScheduleDateBadge extends StatelessWidget {
  const ScheduleDateBadge({
    super.key,
    required this.date,
    required this.isVoting,
  });

  final DateTime date;
  final bool isVoting;

  String get _dayLabel => isVoting ? '투표' : '${date.day}';

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(color: MoaColors.accentText);
    return Container(
      width: 60,
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(vertical: 8),
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: MoaColors.accentTint,
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${date.month}월', style: MoaText.captionStrong.merge(style)),
          Text(_dayLabel, style: MoaText.titleL.merge(style)),
        ],
      ),
    );
  }
}
