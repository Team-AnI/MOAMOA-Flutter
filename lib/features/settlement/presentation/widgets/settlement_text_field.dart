import 'package:flutter/material.dart';

import '../../../../core/theme/moa_theme.dart';

/// Figma 정산 입력 필드입니다. 값의 형식과 업무 검증은 호출자가 전달합니다.
class SettlementTextField extends StatelessWidget {
  const SettlementTextField({
    super.key,
    required this.controller,
    required this.label,
    this.numeric = false,
    this.outlined = false,
    this.validator,
    this.onChanged,
    this.focusNode,
    this.maxLength,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String label;
  final bool numeric;

  /// 총 금액처럼 포커스가 없어도 강조하는 필드입니다(정산 등록 468:1900,
  /// 등록 실패 468:2098). 입력 중인지는 TextFormField의 포커스로 구분합니다.
  final bool outlined;
  final String? Function(String)? validator;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;
  final int? maxLength;
  final bool enabled;

  static const _radius = BorderRadius.all(Radius.circular(16));
  static const _plain = OutlineInputBorder(
    borderRadius: _radius,
    gapPadding: 0,
    borderSide: BorderSide.none,
  );
  static const _accent = OutlineInputBorder(
    borderRadius: _radius,
    gapPadding: 0,
    borderSide: BorderSide(color: MoaColors.accent, width: 2),
  );
  static const _focusedAccent = OutlineInputBorder(
    borderRadius: _radius,
    gapPadding: 0,
    borderSide: BorderSide(color: MoaColors.accent, width: 2.5),
  );
  static const _disabledBorder = OutlineInputBorder(
    borderRadius: _radius,
    gapPadding: 0,
    borderSide: BorderSide(color: MoaColors.textTertiary),
  );
  static const _errorBorder = OutlineInputBorder(
    borderRadius: _radius,
    gapPadding: 0,
    // 정산 금액 오류 시안(468:1960, 468:2029)의 alert/text 색상입니다.
    borderSide: BorderSide(color: MoaColors.danger, width: 1.5),
  );
  OutlineInputBorder get _border => outlined ? _accent : _plain;
  EdgeInsets get _padding =>
      EdgeInsets.symmetric(horizontal: outlined ? 20 : 18, vertical: 16);
  TextInputType get _keyboard =>
      numeric ? TextInputType.number : TextInputType.text;
  String? _validate(String? value) => validator?.call(value ?? '');

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          label,
          style: MoaText.subStrong.copyWith(color: MoaColors.textSecondary),
        ),
      ),
      const SizedBox(height: 8),
      TextFormField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        keyboardType: _keyboard,
        style: MoaText.body.copyWith(color: MoaColors.textPrimary),
        cursorColor: MoaColors.accent,
        maxLength: maxLength,
        onChanged: onChanged,
        validator: _validate,
        decoration: InputDecoration(
          isDense: true,
          constraints: const BoxConstraints(minHeight: 54),
          counterText: '',
          filled: true,
          fillColor: MoaColors.fill,
          contentPadding: _padding,
          border: _border,
          enabledBorder: _border,
          disabledBorder: outlined ? _disabledBorder : _plain,
          focusedBorder: outlined ? _focusedAccent : _accent,
          errorBorder: _errorBorder,
          focusedErrorBorder: _errorBorder,
          errorStyle: MoaText.caption.copyWith(color: MoaColors.danger),
          errorMaxLines: 2,
        ),
      ),
    ],
  );
}
