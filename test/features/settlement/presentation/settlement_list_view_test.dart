import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/app/theme/app_theme.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/features/settlement/presentation/widgets/admin_settlement_summary.dart';
import 'package:moamoa/features/settlement/presentation/widgets/member_settlement_summary.dart';
import 'package:moamoa/features/settlement/presentation/widgets/settlement_list_view.dart';
import 'package:moamoa/features/settlement/presentation/widgets/settlement_record_badge.dart';
import 'package:moamoa/features/settlement/presentation/widgets/settlement_record_icon.dart';
import 'package:moamoa/features/settlement/presentation/widgets/settlement_record_tile.dart';

import 'settlement_list_fixtures.dart';

void main() {
  setUpAll(() async {
    final loader = FontLoader('Pretendard')
      ..addFont(rootBundle.load('assets/fonts/PretendardVariable.ttf'));
    await loader.load();
  });

  Future<void> pumpView(
    WidgetTester tester,
    Widget view, {
    double width = 393,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 788);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Scaffold(body: view),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group(SettlementListView, () {
    testWidgets('전체 버튼을 비활성화했다 다시 켜면 표시와 콜백이 현재 상태를 따른다', (tester) async {
      var calls = 0;
      final colors = <Color>[];
      for (final enabled in [true, false, true]) {
        await pumpView(
          tester,
          memberList(onHistory: enabled ? () => calls++ : null),
        );
        final label = find.text('전체');
        colors.add(
          tester.renderObject<RenderParagraph>(label).text.style!.color!,
        );
        await tester.tap(label);
        await tester.pumpAndSettle();
      }
      expect(colors[0], MoaColors.textSecondary);
      expect(colors[1], isNot(colors[0]));
      expect(colors[2], colors[0]);
      expect(calls, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('기록의 강조 여부를 바꾸면 상태 문구를 해석하지 않고 배지 표시만 바꾼다', (tester) async {
      var calls = 0;
      for (final highlighted in [false, true]) {
        await pumpView(
          tester,
          SettlementListView(
            recordsTitle: '정산 기록',
            records: [
              SettlementRecordTile(
                title: '정산 기록',
                subtitle: '15,000원',
                icon: SettlementRecordIcon.receipt,
                statusLabel: '호출자가 지정한 상태',
                highlighted: highlighted,
                onTap: () => calls++,
              ),
            ],
          ),
        );
        final badge = find.byType(SettlementRecordBadge);
        final container = tester.widget<Container>(
          find.descendant(of: badge, matching: find.byType(Container)),
        );
        expect(
          (container.decoration! as BoxDecoration).color,
          highlighted ? MoaColors.dangerTint : MoaColors.raised,
        );
        expect(
          tester
              .renderObject<RenderParagraph>(find.text('호출자가 지정한 상태'))
              .text
              .style!
              .color,
          highlighted ? MoaColors.danger : MoaColors.textSecondary,
        );
        await tester.tap(find.text('호출자가 지정한 상태'));
        await tester.pumpAndSettle();
      }
      expect(calls, 2);
      expect(tester.takeException(), isNull);
    });

    for (final enabled in [true, false]) {
      testWidgets('전체 버튼이 ${enabled ? '활성' : '비활성'}이면 문구와 화살표가 같은 상태색을 표시한다', (
        tester,
      ) async {
        var calls = 0;
        await pumpView(
          tester,
          memberList(onHistory: enabled ? () => calls++ : null),
        );
        final label = find.text('전체');
        final buttonFinder = find.ancestor(
          of: label,
          matching: find.byType(TextButton),
        );
        final button = tester.widget<TextButton>(buttonFinder);
        final expectedColor = enabled
            ? MoaColors.textSecondary
            : button
                  .defaultStyleOf(tester.element(buttonFinder))
                  .foregroundColor!
                  .resolve({WidgetState.disabled})!;
        final paragraph = tester.renderObject<RenderParagraph>(label);
        expect(paragraph.text.style!.color, expectedColor);
        expect(paragraph.text.style!.fontFamily, 'Pretendard');
        expect(paragraph.text.style!.fontSize, MoaText.sub.fontSize);
        expect(paragraph.text.style!.fontWeight, MoaText.sub.fontWeight);
        final arrow = find.descendant(
          of: buttonFinder,
          matching: find.byType(SvgPicture),
        );
        expect(
          tester.widget<SvgPicture>(arrow).colorFilter,
          ColorFilter.mode(expectedColor, BlendMode.srcIn),
        );
        expect(tester.getSize(arrow), const Size(14, 14));
        expect(button.onPressed != null, enabled);
        await tester.tap(label);
        await tester.pumpAndSettle();
        expect(calls, enabled ? 1 : 0);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('구성원의 납부·전체 보기·기록 누르기를 각각 호출자에게 전달한다', (tester) async {
      var pays = 0;
      var histories = 0;
      var records = 0;
      await pumpView(
        tester,
        memberList(
          onPay: () => pays++,
          onHistory: () => histories++,
          onFirstRecord: () => records++,
        ),
      );

      await tester.tap(find.text('납부하기'));
      await tester.tap(find.text('전체'));
      await tester.tap(find.text('9월 스터디 회식'));
      await tester.pumpAndSettle();

      expect((pays, histories, records), (1, 1, 1));
      expect(find.byType(AdminSettlementSummary), findsNothing);
    });

    testWidgets('관리자 현황 보기는 콜백만 호출하고 전달한 집계를 보여준다', (tester) async {
      var opens = 0;
      await pumpView(tester, adminList(onOpen: () => opens++));

      await tester.tap(find.text('정산 현황 보기'));
      await tester.pumpAndSettle();

      expect(opens, 1);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('2'), findsNWidgets(2));
      expect(find.text('확인 대기'), findsOneWidget);
      expect(find.text('납부하기'), findsNothing);
    });

    testWidgets('콜백이 없는 납부 버튼은 실행할 수 없다', (tester) async {
      await pumpView(tester, memberList(onPay: null));

      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, '납부하기'),
      );
      expect(button.onPressed, isNull);
    });

    for (final isAdmin in [false, true]) {
      testWidgets('콜백이 없는 ${isAdmin ? '관리자' : '구성원'} 버튼도 배경과 문구가 구분된다', (
        tester,
      ) async {
        final label = isAdmin ? '정산 현황 보기' : '납부하기';
        await pumpView(
          tester,
          isAdmin ? adminList(onOpen: null) : memberList(onPay: null),
        );
        final button = find.widgetWithText(FilledButton, label);
        final material = tester.widget<Material>(
          find.descendant(of: button, matching: find.byType(Material)).first,
        );
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(label),
        );
        final color = paragraph.text.style!.color!;
        expect(material.color, isNot(MoaColors.accent));
        expect(color, isNot(MoaColors.textPrimary));
        final contrast =
            (color.computeLuminance() + 0.05) /
            (material.color!.computeLuminance() + 0.05);
        expect(contrast, greaterThanOrEqualTo(4.5));
        expect(tester.widget<FilledButton>(button).onPressed, isNull);
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('320px·글자 2배의 긴 배지는 본문 아래로 배치하고 기록 누르기를 전달한다', (tester) async {
      const title = '이번 달 전체 구성원이 함께하는 긴 정산 기록';
      const subtitle = '999,999,999원 · 12월 31일까지';
      const status = '관리자의 납부 확인을 기다리는 중';
      var taps = 0;
      await pumpView(
        tester,
        SettlementListView(
          recordsTitle: '내 정산 기록',
          records: [
            SettlementRecordTile(
              title: title,
              subtitle: subtitle,
              icon: SettlementRecordIcon.receipt,
              statusLabel: status,
              onTap: () => taps++,
            ),
          ],
        ),
        width: 320,
        scale: 2,
      );
      final titleRect = tester.getRect(find.text(title));
      final subtitleRect = tester.getRect(find.text(subtitle));
      final badgeRect = tester.getRect(find.byType(SettlementRecordBadge));
      expect(badgeRect.top, greaterThanOrEqualTo(subtitleRect.bottom));
      expect(
        titleRect.width,
        greaterThan(
          tester.getSize(find.byType(SettlementRecordTile)).width / 2,
        ),
      );
      await tester.ensureVisible(find.byType(SettlementRecordBadge));
      await tester.tap(find.text(status));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(find.text(subtitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('빈 목록은 호출자가 제공한 안내를 표시하고 가짜 기록을 만들지 않는다', (tester) async {
      await pumpView(
        tester,
        const SettlementListView(
          recordsTitle: '내 정산 기록',
          records: [],
          emptyState: Text('호출자가 제공한 빈 목록 안내'),
        ),
      );

      expect(find.text('호출자가 제공한 빈 목록 안내'), findsOneWidget);
      expect(find.byType(SettlementRecordTile), findsNothing);
      expect(find.byType(MemberSettlementSummary), findsNothing);
      expect(find.byType(AdminSettlementSummary), findsNothing);
    });

    testWidgets('새 표시 값으로 다시 그리면 이전 요약·기록과 동작이 남지 않는다', (tester) async {
      var oldCalls = 0;
      await pumpView(tester, memberList(onPay: () => oldCalls++));
      await pumpView(tester, adminList());

      expect(find.text('내가 낼 회비'), findsNothing);
      expect(find.text('15,000원'), findsNothing);
      expect(find.text('납부하기'), findsNothing);
      expect(find.byType(SettlementRecordTile), findsNWidgets(2));
      expect(oldCalls, 0);
    });

    for (final isAdmin in [false, true]) {
      testWidgets('320px·글자 2배에서도 ${isAdmin ? '관리자' : '구성원'} 목록 끝까지 스크롤한다', (
        tester,
      ) async {
        await pumpView(
          tester,
          isAdmin ? adminList() : memberList(),
          width: 320,
          scale: 2,
        );

        await tester.scrollUntilVisible(
          find.text('여름 MT'),
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        expect(find.text('여름 MT'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('긴 금액·제목·상태도 320px·글자 2배에서 잘라 버리지 않는다', (tester) async {
      const longTitle = '이번 달 전체 구성원이 함께하는 긴 정산 기록';
      const longStatus = '관리자의 납부 확인을 기다리는 중';
      await pumpView(
        tester,
        const SettlementListView(
          recordsTitle: '내 정산 기록',
          summary: MemberSettlementSummary(
            amountLabel: '999,999,999원',
            description: longTitle,
            statusLabel: longStatus,
            onPay: null,
          ),
          records: [
            SettlementRecordTile(
              title: longTitle,
              subtitle: '999,999,999원 · 12월 31일까지',
              icon: SettlementRecordIcon.receipt,
              statusLabel: longStatus,
            ),
          ],
        ),
        width: 320,
        scale: 2,
      );

      await tester.scrollUntilVisible(
        find.text(longTitle).last,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      // 화면 밖의 요약은 ListView가 폐기할 수 있습니다. 스크롤한 기록의 원문을 확인합니다.
      expect(
        find.descendant(
          of: find.byType(SettlementRecordTile),
          matching: find.text(longTitle),
        ),
        findsOneWidget,
      );
      expect(
        find
            .descendant(
              of: find.byType(SettlementRecordTile),
              matching: find.text(longTitle),
            )
            .hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
