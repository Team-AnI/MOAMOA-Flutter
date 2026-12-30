import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/app/theme/app_theme.dart';
import 'package:moamoa/features/group/presentation/widgets/group_design.dart';
import 'package:moamoa/features/group/presentation/widgets/group_icon.dart';
import 'package:moamoa/features/group/presentation/widgets/group_invite_failure_card.dart';
import 'package:moamoa/features/group/presentation/widgets/group_invite_inactive_card.dart';
import 'package:moamoa/features/group/presentation/widgets/group_invite_loading_card.dart';
import 'package:moamoa/features/group/presentation/widgets/group_page_layout.dart';
import 'package:moamoa/features/group/presentation/widgets/group_page_title.dart';

import '../group_list_design_test.dart' show capture;

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Pretendard',
    )..addFont(rootBundle.load('assets/fonts/PretendardVariable.ttf'))).load();
  });

  Future<void> open(
    WidgetTester tester,
    Widget card, {
    Size size = const Size(393, 852),
    double textScale = 1,
    GlobalKey? boundary,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: GroupPageLayout(
            isBack: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const GroupPageTitle(
                  title: '구성원 초대',
                  subtitle: '코드나 링크를 받은 사람만 들어올 수 있어요.',
                ),
                card,
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group(GroupInviteLoadingCard, () {
    testWidgets('조회 중에는 접근성 안내만 제공하고 코드 동작을 노출하지 않는다', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, const GroupInviteLoadingCard());

      expect(find.bySemanticsLabel('초대 코드를 불러오는 중'), findsOneWidget);
      expect(find.text('코드 복사'), findsNothing);
      expect(find.text('링크 공유'), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      expect(
        tester.getSize(find.byType(GroupInviteLoadingCard)),
        const Size(353, 170),
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  });

  group(GroupInviteInactiveCard, () {
    testWidgets('비활성 안내를 표시하고 복사·공유·재시도 동작을 제공하지 않는다', (tester) async {
      await open(tester, const GroupInviteInactiveCard());

      expect(find.text('코드 없음'), findsOneWidget);
      expect(find.text('초대 코드가 꺼져 있어 지금은 아무도 들어올 수 없어요'), findsOneWidget);
      expect(find.text('코드 복사'), findsNothing);
      expect(find.text('링크 공유'), findsNothing);
      expect(find.text('다시 시도'), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      expect(tester.getSize(find.byType(GroupInviteInactiveCard)).width, 353);
      expect(tester.takeException(), isNull);
    });
  });

  group(GroupInviteFailureCard, () {
    testWidgets('실패 안내와 공통 경고 아이콘을 표시하고 누른 횟수만큼 재시도를 전달한다', (tester) async {
      var calls = 0;
      await open(
        tester,
        GroupInviteFailureCard(
          message: '연결을 확인하고 다시 시도해 주세요',
          onRetry: () => calls++,
        ),
      );

      expect(find.text('초대 코드를 불러오지 못했어요'), findsOneWidget);
      expect(find.text('연결을 확인하고 다시 시도해 주세요'), findsOneWidget);
      final warning = find.byWidgetPredicate(
        (w) => w is GroupIcon && w.name == 'warning_circle',
      );
      final retry = find.byWidgetPredicate(
        (w) => w is GroupIcon && w.name == 'invite_retry',
      );
      expect(tester.getSize(warning), const Size(22, 22));
      final warningSvg = find.descendant(
        of: warning,
        matching: find.byType(SvgPicture),
      );
      expect(
        tester.widget<SvgPicture>(warningSvg).colorFilter,
        const ColorFilter.mode(GroupDesign.danger, BlendMode.srcIn),
      );
      expect(tester.getSize(retry), const Size(16, 16));
      expect(calls, 0);
      await tester.tap(find.text('다시 시도'));
      await tester.pump();
      expect(calls, 1);
      await tester.pumpAndSettle();
      expect(calls, 1);
      await tester.tap(find.text('다시 시도'));
      expect(calls, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('재시도를 제공하지 않으면 실패 안내만 표시한다', (tester) async {
      await open(
        tester,
        const GroupInviteFailureCard(message: '접근 권한을 확인해 주세요.', onRetry: null),
      );
      expect(find.text('접근 권한을 확인해 주세요.'), findsOneWidget);
      expect(find.text('다시 시도'), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('초대 코드 상태 카드 반응형 배치', () {
    for (final size in [
      const Size(320, 568),
      const Size(393, 852),
      const Size(568, 320),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          '${size.width}×${size.height} 글자 $scale 배율에서 상태와 긴 안내가 잘리지 않는다',
          (tester) async {
            for (final card in <Widget>[
              const GroupInviteLoadingCard(),
              const GroupInviteInactiveCard(),
              GroupInviteFailureCard(
                message: '연결을 확인하고 다시 시도해 주세요. ' * 4,
                onRetry: () {},
              ),
            ]) {
              await open(tester, card, size: size, textScale: scale);
              expect(tester.takeException(), isNull);
              if (card is GroupInviteFailureCard) {
                await tester.ensureVisible(find.text('다시 시도'));
                await tester.tap(find.text('다시 시도'));
                expect(tester.takeException(), isNull);
              }
            }
          },
        );
      }
    }
  });

  group('초대 코드 상태 시안 대조', () {
    for (final entry in <String, Widget>{
      'loading': const GroupInviteLoadingCard(),
      'inactive': const GroupInviteInactiveCard(),
      'failure': GroupInviteFailureCard(
        message: '연결을 확인하고 다시 시도해 주세요',
        onRetry: () {},
      ),
    }.entries) {
      testWidgets('${entry.key} 상태를 기본 Figma 폭에서 표시한다', (tester) async {
        final boundary = GlobalKey();
        await open(tester, entry.value, boundary: boundary);
        expect(tester.takeException(), isNull);
        await capture(tester, boundary, 'invite-${entry.key}');
      });
    }
  });
}
