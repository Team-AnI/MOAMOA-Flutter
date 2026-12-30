import 'package:flutter/material.dart';
import 'package:moamoa/core/theme/moa_theme.dart';

/// 화면 아래 버튼 둘 중 덜 강조하는 버튼입니다. 회색 바탕에 진한 글자입니다. (Figma "[P0] 일정 투표" 관리자 "내 시간 저장")
///
/// [onPressed] 가 null 이면 흐리게 보이고 눌리지 않습니다.
class VoteSecondaryButton extends StatelessWidget {
  const VoteSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: MoaColors.fill,
          foregroundColor: MoaColors.textPrimary,
          disabledBackgroundColor: MoaColors.fill,
          disabledForegroundColor: MoaColors.onDarkSecondary,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          // 버튼 글자 스타일은 앱 테마 글꼴을 물려받지 않아서 글꼴을 직접 지정합니다.
          textStyle: MoaText.button.copyWith(fontFamily: 'Pretendard'),
        ),
        child: Text(label),
      ),
    );
  }
}
