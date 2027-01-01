import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/moa_theme.dart';
import '../../../../core/utils/moa_snack_bar.dart';
import '../../../../core/widgets/moa_app_bar.dart';
import '../../../group/presentation/widgets/group_feedback_card.dart';
import 'settlement_record_badge.dart';
import 'settlement_summary_card.dart';

/// 송금할 금액·계좌와 납부 사실 제출 동작을 표시하는 독립 UI입니다.
///
/// 실제 개인 청구액·기한·실패 문구와 제출 진행 여부는 호출자가 전달합니다.
/// 제출 가능 여부·요청·오류 해석·성공 화면 이동은 호출자가 담당합니다.
/// [onSubmit]이 null이거나 [isSubmitting]이면 제출 버튼을 비활성화합니다.
/// [submissionError]는 재시도 시작 시 숨기며, 상태를 이 뷰에 따로 저장하지 않습니다.
/// 내용이 짧으면 하단 동작을 화면 아래에 두고, 길면 본문과 함께 스크롤합니다.
class SettlementPaymentView extends StatelessWidget {
  const SettlementPaymentView({
    super.key,
    required this.title,
    required this.dueLabel,
    required this.amountLabel,
    required this.amountDescription,
    required this.bankName,
    required this.accountNumber,
    required this.accountHolder,
    required this.onBack,
    required this.onSubmit,
    this.isSubmitting = false,
    this.submissionError,
  });

  final String title;
  final String dueLabel;
  final String amountLabel;
  final String amountDescription;
  final String bankName;
  final String accountNumber;
  final String accountHolder;
  final VoidCallback onBack;
  final VoidCallback? onSubmit;
  final bool isSubmitting;
  final String? submissionError;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: MoaAppBar(onBack: onBack),
    body: CustomScrollView(
      slivers: [
        SliverList.list(
          children: [
            _PaymentHeader(title: title, dueLabel: dueLabel),
            _PaymentAmount(
              amountLabel: amountLabel,
              description: amountDescription,
            ),
            _PaymentAccount(
              bankName: bankName,
              accountNumber: accountNumber,
              accountHolder: accountHolder,
            ),
          ],
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: _PaymentFooter(
              isSubmitting: isSubmitting,
              submissionError: submissionError,
              onSubmit: onSubmit,
            ),
          ),
        ),
      ],
    ),
  );
}

class _PaymentHeader extends StatelessWidget {
  const _PaymentHeader({required this.title, required this.dueLabel});

  final String title;
  final String dueLabel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const SettlementRecordBadge(label: '미납', highlighted: true),
            Container(
              constraints: const BoxConstraints(minHeight: 26),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: MoaColors.fill,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                dueLabel,
                style: MoaText.captionStrong.copyWith(
                  color: MoaColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(title, style: MoaText.titleXl),
      ],
    ),
  );
}

class _PaymentAmount extends StatelessWidget {
  const _PaymentAmount({required this.amountLabel, required this.description});

  final String amountLabel;
  final String description;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: SettlementSummaryCard(
      children: [
        Text(
          '내가 낼 금액',
          style: MoaText.sub.copyWith(color: MoaColors.onDarkSecondary),
        ),
        Text(
          amountLabel,
          style: MoaText.titleXl.copyWith(
            fontSize: 30,
            height: 1.3,
            letterSpacing: -0.8,
            color: MoaColors.textInverse,
          ),
        ),
        Text(
          description,
          style: MoaText.sub.copyWith(color: MoaColors.onDarkSecondary),
        ),
      ],
    ),
  );
}

class _PaymentAccount extends StatelessWidget {
  const _PaymentAccount({
    required this.bankName,
    required this.accountNumber,
    required this.accountHolder,
  });

  final String bankName;
  final String accountNumber;
  final String accountHolder;

  String get _accountLabel => '$bankName $accountNumber';
  String get _holderLabel => '예금주 $accountHolder';

  Future<void> _copyAccount(BuildContext context) async {
    try {
      await Clipboard.setData(ClipboardData(text: accountNumber));
    } on PlatformException {
      if (context.mounted) {
        showMoaSnackBar(context, message: '계좌번호를 복사하지 못했어요. 다시 시도해 주세요.');
      }
      return;
    }
    if (context.mounted) {
      showMoaSnackBar(context, message: '계좌번호를 복사했어요.');
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('이 계좌로 보내 주세요', style: MoaText.titleM),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: MoaColors.fill,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              // 은행 아이콘
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: MoaColors.raised,
                  borderRadius: BorderRadius.circular(13),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  'assets/group/settlement_bank.svg',
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: 12),
              // 은행명·계좌번호와 예금주
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_accountLabel, style: MoaText.bodyStrong),
                    const SizedBox(height: 2),
                    Text(
                      _holderLabel,
                      style: MoaText.sub.copyWith(
                        color: MoaColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // 계좌번호 복사
              FilledButton(
                onPressed: () => _copyAccount(context),
                style: FilledButton.styleFrom(
                  backgroundColor: MoaColors.accentTint,
                  foregroundColor: MoaColors.accentText,
                  textStyle: Theme.of(context).textTheme.labelLarge
                      ?.merge(MoaText.bodyStrong),
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  shape: const StadiumBorder(),
                ),
                child: const Text('복사'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _PaymentFooter extends StatelessWidget {
  const _PaymentFooter({
    required this.isSubmitting,
    required this.submissionError,
    required this.onSubmit,
  });

  final bool isSubmitting;
  final String? submissionError;
  final VoidCallback? onSubmit;

  VoidCallback? get _submitAction => isSubmitting ? null : onSubmit;
  String get _submitLabel => isSubmitting ? '제출 중…' : '납부했어요';
  String? get _visibleError => isSubmitting ? null : submissionError;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_visibleError case final message?) ...[
            GroupFeedbackCard(
              title: '납부 제출을 보내지 못했어요',
              message: message,
              warning: true,
            ),
            const SizedBox(height: 8),
          ],
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: FilledButton(
              onPressed: _submitAction,
              style: FilledButton.styleFrom(
                backgroundColor: MoaColors.accent,
                foregroundColor: MoaColors.textInverse,
                disabledBackgroundColor: MoaColors.fill,
                disabledForegroundColor: MoaColors.textTertiary,
                textStyle: Theme.of(context).textTheme.labelLarge
                    ?.merge(MoaText.button),
                minimumSize: const Size.fromHeight(56),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(_submitLabel),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '송금은 쓰시는 은행 앱에서 해 주세요.',
            textAlign: TextAlign.center,
            style: MoaText.caption.copyWith(color: MoaColors.textSecondary),
          ),
        ],
      ),
    ),
  );
}
