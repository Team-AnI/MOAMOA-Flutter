import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/app/theme/app_theme.dart';
import 'package:moamoa/features/settlement/presentation/widgets/settlement_payment_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final font = FontLoader('Pretendard')
      ..addFont(rootBundle.load('assets/fonts/PretendardVariable.ttf'));
    await font.load();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<void> pumpView(
    WidgetTester tester, {
    String title = '9월 스터디 회식 정산',
    String amount = '15,001원',
    String accountNumber = '3333-01-1234567',
    bool busy = false,
    String? error,
    VoidCallback? onSubmit,
    VoidCallback? onBack,
    bool disabled = false,
    double width = 393,
    double height = 852,
    double scale = 1,
    bool longValues = false,
    EdgeInsets insets = const EdgeInsets.only(top: 59, bottom: 34),
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, height),
            textScaler: TextScaler.linear(scale),
            padding: insets,
            viewPadding: insets,
          ),
          child: SettlementPaymentView(
            title: title,
            dueLabel: '9월 16일까지 · D-3',
            amountLabel: amount,
            amountDescription: '120,000원을 8명이 나눠요',
            bankName: longValues ? '아주 긴 이름의 테스트 은행' : '카카오뱅크',
            accountNumber: accountNumber,
            accountHolder: longValues ? '아주 긴 이름의 테스트 예금주' : '김도윤',
            onBack: onBack ?? () {},
            onSubmit: disabled ? null : onSubmit ?? () {},
            isSubmitting: busy,
            submissionError: error,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder submitButton() => find.widgetWithText(FilledButton, '납부했어요');

  group(SettlementPaymentView, () {
    testWidgets('기본 계좌 카드는 복사 버튼 때문에 시안 높이보다 늘어나지 않는다', (tester) async {
      await pumpView(tester);
      final card = find
          .ancestor(
            of: find.text('카카오뱅크 3333-01-1234567'),
            matching: find.byType(Container),
          )
          .first;
      expect(tester.getSize(card), const Size(353, 76));
      expect(
        tester.getSize(find.widgetWithText(FilledButton, '복사')).height,
        40,
      );
    });

    for (final error in [null, '잠시 후 다시 시도해 주세요']) {
      testWidgets(
        '기본 시안의 ${error == null ? '정상' : '실패'} 화면은 제출 버튼의 하단 위치를 유지한다',
        (tester) async {
          await pumpView(tester, error: error, insets: EdgeInsets.zero);

          final button = tester.getRect(submitButton());
          expect(button.left, 20);
          expect(button.width, 353);
          expect(button.height, 56);
          expect(button.top, closeTo(750, 0.5));
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('개인 금액을 전달하면 나눗셈으로 바꾸지 않고 계좌와 함께 표시한다', (tester) async {
      await pumpView(tester);

      expect(find.text('15,001원'), findsOneWidget);
      expect(find.text('15,000원'), findsNothing);
      expect(find.text('120,000원을 8명이 나눠요'), findsOneWidget);
      expect(find.text('카카오뱅크 3333-01-1234567'), findsOneWidget);
      expect(find.text('예금주 김도윤'), findsOneWidget);
      expect(find.text('송금 완료 화면 첨부'), findsNothing);
      expect(find.text('납부 제출을 보내지 못했어요'), findsNothing);
    });

    testWidgets('납부했어요와 뒤로가기를 누르면 각 동작을 한 번씩 실행한다', (tester) async {
      var submissions = 0;
      var backs = 0;
      await pumpView(
        tester,
        onSubmit: () => submissions++,
        onBack: () => backs++,
      );

      await tester.tap(submitButton());
      await tester.tap(find.byType(IconButton));

      expect(submissions, 1);
      expect(backs, 1);
      expect(find.text('9월 스터디 회식 정산'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('제출 중에는 기존 실패 안내를 숨기고 반복 탭도 제출하지 않는다', (tester) async {
      var calls = 0;
      await pumpView(
        tester,
        busy: true,
        error: '잠시 후 다시 시도해 주세요',
        onSubmit: () => calls++,
      );
      final button = find.widgetWithText(FilledButton, '제출 중…');

      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      await tester.tap(button);
      await tester.tap(button);

      expect(calls, 0);
      expect(find.text('납부 제출을 보내지 못했어요'), findsNothing);
    });

    testWidgets('제출 불가 콜백을 전달하면 진행 중이 아니어도 제출을 비활성화한다', (tester) async {
      await pumpView(tester, disabled: true);
      expect(tester.widget<FilledButton>(submitButton()).onPressed, isNull);
    });

    testWidgets('실패 후 재시도와 종료 상태를 전달하면 안내와 제출 가능 여부를 갱신한다', (tester) async {
      var calls = 0;
      await pumpView(tester, error: '잠시 후 다시 시도해 주세요');
      expect(find.text('납부 제출을 보내지 못했어요'), findsOneWidget);
      expect(find.text('15,001원'), findsOneWidget);
      expect(find.text('카카오뱅크 3333-01-1234567'), findsOneWidget);

      await pumpView(tester, busy: true);
      expect(find.text('납부 제출을 보내지 못했어요'), findsNothing);
      await pumpView(tester, onSubmit: () => calls++);
      await tester.tap(submitButton());

      expect(calls, 1);
      expect(find.text('잠시 후 다시 시도해 주세요'), findsNothing);
    });

    testWidgets('다른 정산의 표시값과 콜백으로 바꾸면 이전 값을 사용하지 않는다', (tester) async {
      var previousCalls = 0;
      var currentCalls = 0;
      await pumpView(tester, onSubmit: () => previousCalls++);
      await pumpView(
        tester,
        title: '다음 정산',
        amount: '30,002원',
        accountNumber: '999-123',
        onSubmit: () => currentCalls++,
      );
      await tester.tap(submitButton());

      expect(find.text('9월 스터디 회식 정산'), findsNothing);
      expect(find.text('15,001원'), findsNothing);
      expect(find.text('30,002원'), findsOneWidget);
      expect(find.text('카카오뱅크 999-123'), findsOneWidget);
      expect(previousCalls, 0);
      expect(currentCalls, 1);
    });

    testWidgets('계좌 복사가 끝나기 전에는 성공 안내를 표시하지 않는다', (tester) async {
      final completion = Completer<void>();
      String? copied;
      var submits = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copied = (call.arguments as Map)['text'] as String;
              await completion.future;
            }
            return null;
          });
      await pumpView(tester, onSubmit: () => submits++);
      await tester.tap(find.text('복사'));
      await tester.pump();
      expect(find.text('계좌번호를 복사했어요.'), findsNothing);
      expect(copied, '3333-01-1234567');
      completion.complete();
      await tester.pumpAndSettle();

      expect(find.text('계좌번호를 복사했어요.'), findsOneWidget);
      expect(submits, 0);
    });

    testWidgets('클립보드가 실패하면 복사 성공 대신 실패 안내를 표시한다', (tester) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              throw PlatformException(code: 'unavailable');
            }
            return null;
          });
      await pumpView(tester);
      await tester.tap(find.text('복사'));
      await tester.pumpAndSettle();

      expect(find.text('계좌번호를 복사했어요.'), findsNothing);
      expect(find.text('계좌번호를 복사하지 못했어요. 다시 시도해 주세요.'), findsOneWidget);
      expect(find.text('납부 제출을 보내지 못했어요'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('복사 중 화면이 닫히면 완료 뒤 화면 접근 오류가 발생하지 않는다', (tester) async {
      final completion = Completer<void>();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') await completion.future;
            return null;
          });
      await pumpView(tester);
      await tester.tap(find.text('복사'));
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      completion.complete();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('실패 안내를 표시하면 접근성 알림과 한글 버튼 폰트를 유지한다', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await pumpView(tester, error: '잠시 후 다시 시도해 주세요');
        expect(
          find.bySemanticsLabel(RegExp('납부 제출을 보내지 못했어요')),
          findsOneWidget,
        );
        for (final label in ['복사', '납부했어요']) {
          final text = tester.renderObject<RenderParagraph>(find.text(label));
          expect(text.text.style!.fontFamily, 'Pretendard');
        }
      } finally {
        semantics.dispose();
      }
    });

    for (final width in [393.0, 320.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('폭 ${width}px·글자 $scale배에서 긴 계좌를 읽고 복사·제출한다', (
          tester,
        ) async {
          var submits = 0;
          String? copied;
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, (call) async {
                if (call.method == 'Clipboard.setData') {
                  copied = (call.arguments as Map)['text'] as String;
                }
                return null;
              });
          await pumpView(
            tester,
            title: '매우 긴 정산 이름을 전달했을 때도 전체 내용을 읽을 수 있는 정산',
            amount: '999,999,999,999,999원',
            accountNumber: '123456789012345678901234567890',
            width: width,
            height: 568,
            scale: scale,
            longValues: true,
            error: '잠시 후 다시 시도해 주세요',
            onSubmit: () => submits++,
          );
          await tester.scrollUntilVisible(
            find.text('복사'),
            120,
            scrollable: find.byType(Scrollable),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.tap(find.text('복사'));
          await tester.pumpAndSettle();
          expect(copied, '123456789012345678901234567890');
          await tester.drag(find.byType(SnackBar), const Offset(0, 200));
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            submitButton(),
            120,
            scrollable: find.byType(Scrollable),
          );
          await tester.pumpAndSettle();
          expect(
            tester.getBottomRight(submitButton()).dy,
            lessThanOrEqualTo(534),
          );
          await tester.tap(submitButton());
          expect(submits, 1);
          expect(tester.takeException(), isNull);
        });
      }
    }

    for (final scale in [1.0, 2.0]) {
      testWidgets('작은 가로 화면·글자 $scale배에서 계좌 복사와 하단 제출을 차례로 실행한다', (
        tester,
      ) async {
        String? copied;
        var submits = 0;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'Clipboard.setData') {
                copied = (call.arguments as Map)['text'] as String;
              }
              return null;
            });
        await pumpView(
          tester,
          width: 568,
          height: 320,
          scale: scale,
          insets: EdgeInsets.zero,
          title: List.filled(50, '정').join(),
          accountNumber: '123456789012345678901234567890',
          longValues: true,
          error: '잠시 후 다시 시도해 주세요',
          onSubmit: () => submits++,
        );

        final scrollable = find.byType(Scrollable);
        final copy = find.widgetWithText(FilledButton, '복사');
        await tester.scrollUntilVisible(copy, 120, scrollable: scrollable);
        await tester.pumpAndSettle();
        await tester.tap(copy);
        await tester.pumpAndSettle();
        expect(copied, '123456789012345678901234567890');

        await tester.drag(find.byType(SnackBar), const Offset(0, 200));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          submitButton(),
          120,
          scrollable: scrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(submitButton());
        expect(submits, 1);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
