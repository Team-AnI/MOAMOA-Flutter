import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/widgets/moa_sheet_grabber.dart';
import 'package:moamoa/features/schedule/presentation/schedule_create_mode.dart';
import 'package:moamoa/features/schedule/presentation/widgets/schedule_create_mode_sheet.dart';

void main() {
  /// 버튼을 눌러 시트를 열고, 시트가 돌려준 값을 [onResult] 로 알려줍니다.
  Future<void> openSheet(
    WidgetTester tester,
    ValueChanged<ScheduleCreateMode?> onResult,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => onResult(
                await showModalBottomSheet<ScheduleCreateMode>(
                  context: context,
                  builder: (_) => const ScheduleCreateModeSheet(),
                ),
              ),
              child: const Text('시트 열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('시트 열기'));
    await tester.pumpAndSettle();
  }

  group(ScheduleCreateModeSheet, () {
    testWidgets('손잡이와 질문, 두 방식의 이름과 설명을 보여준다', (tester) async {
      await openSheet(tester, (_) {});

      expect(find.byType(MoaSheetGrabber), findsOneWidget);
      expect(find.text('시간을 어떻게 정할까요?'), findsOneWidget);
      expect(find.text('바로 정하기'), findsOneWidget);
      expect(find.text('시작 일시를 직접 입력해요'), findsOneWidget);
      expect(find.text('투표로 정하기'), findsOneWidget);
      expect(find.text('후보 시간을 투표로 정해요'), findsOneWidget);
    });

    testWidgets('바로 정하기를 누르면 direct 를 돌려주며 닫힌다', (tester) async {
      ScheduleCreateMode? result;
      await openSheet(tester, (mode) => result = mode);

      await tester.tap(find.text('바로 정하기'));
      await tester.pumpAndSettle();

      expect(result, ScheduleCreateMode.direct);
      expect(find.byType(ScheduleCreateModeSheet), findsNothing);
    });

    testWidgets('투표로 정하기를 누르면 vote 를 돌려주며 닫힌다', (tester) async {
      ScheduleCreateMode? result;
      await openSheet(tester, (mode) => result = mode);

      await tester.tap(find.text('투표로 정하기'));
      await tester.pumpAndSettle();

      expect(result, ScheduleCreateMode.vote);
    });

    testWidgets('기본 글자 크기에서는 선택 카드 높이가 Figma 와 같은 70 이다', (tester) async {
      await openSheet(tester, (_) {});

      final card = find.ancestor(
        of: find.text('바로 정하기'),
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(card).height, 70);
    });

    for (final width in [393.0, 320.0]) {
      testWidgets('너비 $width 에서 글자를 2배로 키워도 설명이 잘리지 않고 방식을 고를 수 있다', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 852);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        ScheduleCreateMode? result;
        await openSheet(tester, (mode) => result = mode);

        expect(tester.takeException(), isNull);
        expect(find.text('시작 일시를 직접 입력해요'), findsOneWidget);
        expect(find.text('후보 시간을 투표로 정해요'), findsOneWidget);

        await tester.tap(find.text('투표로 정하기'));
        await tester.pumpAndSettle();

        expect(result, ScheduleCreateMode.vote);
      });
    }

    testWidgets('고르지 않고 닫으면 null 을 돌려준다', (tester) async {
      ScheduleCreateMode? result = ScheduleCreateMode.direct;
      await openSheet(tester, (mode) => result = mode);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(result, isNull);
    });
  });
}
