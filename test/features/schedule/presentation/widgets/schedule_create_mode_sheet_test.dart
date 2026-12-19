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

    testWidgets('고르지 않고 닫으면 null 을 돌려준다', (tester) async {
      ScheduleCreateMode? result = ScheduleCreateMode.direct;
      await openSheet(tester, (mode) => result = mode);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(result, isNull);
    });
  });
}
