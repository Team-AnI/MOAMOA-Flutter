import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/core/widgets/moa_sheet_grabber.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';

import '../schedule_format.dart';
import '../schedule_response_status_label.dart';

/// 내 참석 여부를 고르는 시트입니다. (Figma "참석 응답 시트")
///
/// 참석·미정·불참 중 하나를 고르고 "응답 보내기"를 누르면 고른 답을 돌려줍니다. 그냥 닫으면 null 입니다.
/// 고르기 전이거나 이미 보낸 답([initialOption])에서 바꾸지 않았으면 보내기 버튼이 꺼져 있습니다.
class ScheduleResponseSheet extends StatefulWidget {
  const ScheduleResponseSheet({
    super.key,
    required this.scheduleTitle,
    required this.responseDeadline,
    this.initialOption,
  });

  final String scheduleTitle;

  /// 응답을 바꿀 수 있는 마지막 일시(API 2-7 responseDeadlineAt, 정하지 않았으면 일정 시작 일시)
  final DateTime responseDeadline;

  /// 이미 보낸 답. 처음 응답하면 null 입니다.
  final ScheduleResponseStatus? initialOption;

  @override
  State<ScheduleResponseSheet> createState() => _ScheduleResponseSheetState();
}

/// 지금 고른 답을 들고 있습니다.
class _ScheduleResponseSheetState extends State<ScheduleResponseSheet> {
  late ScheduleResponseStatus? _picked = widget.initialOption;

  /// 시트에 보여줄 순서입니다. 서버 값 순서와 달리 미정을 가운데에 둡니다.
  static const _options = [
    ScheduleResponseStatus.attending,
    ScheduleResponseStatus.undecided,
    ScheduleResponseStatus.notAttending,
  ];

  bool get _canSend => _picked != null && _picked != widget.initialOption;

  VoidCallback? get _onSend => _canSend ? _send : null;

  void _send() => Navigator.pop(context, _picked);

  void _pick(ScheduleResponseStatus option) => setState(() => _picked = option);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const MoaSheetGrabber(),
            _Head(
              scheduleTitle: widget.scheduleTitle,
              responseDeadline: widget.responseDeadline,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                spacing: 8,
                children: [
                  for (final option in _options)
                    _OptionTile(
                      option: option,
                      picked: option == _picked,
                      onTap: () => _pick(option),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 46, 20, 20),
              child: _SendButton(onPressed: _onSend),
            ),
          ],
        ),
      ),
    );
  }
}

/// 시트 제목("9월 정기 모임에 참석하나요?")과 응답을 바꿀 수 있는 기한입니다.
class _Head extends StatelessWidget {
  const _Head({required this.scheduleTitle, required this.responseDeadline});

  final String scheduleTitle;
  final DateTime responseDeadline;

  String get _title => '$scheduleTitle에 참석하나요?';

  String get _deadlineGuide =>
      '응답은 ${responseDeadline.toLocal().fieldLabel}까지 바꿀 수 있어요.';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(_title, style: MoaText.titleL),
          Text(
            _deadlineGuide,
            style: MoaText.body.copyWith(color: MoaColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// 답 하나입니다. 고르면 파란 배경·검정 테두리에 체크 표시가 붙습니다.
class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.picked,
    required this.onTap,
  });

  final ScheduleResponseStatus option;
  final bool picked;
  final VoidCallback onTap;

  static const _radius = BorderRadius.all(Radius.circular(16));

  Color get _background => picked ? MoaColors.accentTint : MoaColors.fill;

  TextStyle get _labelStyle => picked
      ? MoaText.bodyStrong.copyWith(color: MoaColors.accentText)
      : MoaText.body.copyWith(color: MoaColors.textPrimary);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _background,
      shape: RoundedRectangleBorder(
        borderRadius: _radius,
        side: picked
            ? const BorderSide(color: MoaColors.accent, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: _radius,
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Row(
            children: [
              Expanded(child: Text(option.label, style: _labelStyle)),
              _CheckMark(picked: picked),
            ],
          ),
        ),
      ),
    );
  }
}

/// 오른쪽 동그라미입니다. 고르면 검정 바탕에 흰 체크, 아니면 회색 테두리만 있습니다.
class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.picked});

  final bool picked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: picked ? MoaColors.accent : null,
        border: picked
            ? null
            : Border.all(color: MoaColors.onDarkSecondary, width: 1.5),
      ),
      child: picked ? SvgPicture.asset('assets/icons/check_bold.svg') : null,
    );
  }
}

/// "응답 보내기" 버튼입니다. [onPressed] 가 null 이면 회색으로 꺼집니다.
class _SendButton extends StatelessWidget {
  const _SendButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: MoaColors.accent,
          foregroundColor: MoaColors.textInverse,
          disabledBackgroundColor: MoaColors.fill,
          disabledForegroundColor: MoaColors.onDarkSecondary,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          // 버튼 글자 스타일은 앱 테마 글꼴을 물려받지 않아서 글꼴을 직접 지정합니다.
          textStyle: MoaText.button.copyWith(fontFamily: 'Pretendard'),
        ),
        child: const Text('응답 보내기'),
      ),
    );
  }
}
