import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_response_status.dart';
import 'package:moamoa/features/schedule/presentation/schedule_response_status_label.dart';
import 'package:moamoa/features/schedule/presentation/widgets/schedule_response_sheet.dart';

void main() {
  late ScheduleResponseStatus? sent;
  late bool closed;

  setUp(() {
    sent = null;
    closed = false;
  });

  /// 버튼을 누르면 시트를 열고, 시트가 닫히면 돌려받은 답을 기록합니다.
  Future<void> openSheet(
    WidgetTester tester, {
    ScheduleResponseStatus? initialOption,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  sent = await showModalBottomSheet<ScheduleResponseStatus>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (_) => ScheduleResponseSheet(
                      scheduleTitle: '9월 정기 모임',
                      responseDeadline: DateTime(2026, 9, 15, 23, 59),
                      initialOption: initialOption,
                    ),
                  );
                  closed = true;
                },
                child: const Text('열기'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
  }

  FilledButton sendButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, '응답 보내기'));

  group(ScheduleResponseSheet, () {
    testWidgets('일정 이름으로 묻고, 응답을 바꿀 수 있는 기한을 안내한다', (tester) async {
      await openSheet(tester);

      expect(find.text('9월 정기 모임에 참석하나요?'), findsOneWidget);
      expect(find.text('응답은 9월 15일(화) 23:59까지 바꿀 수 있어요.'), findsOneWidget);
      for (final option in ScheduleResponseStatus.values) {
        expect(find.text(option.label), findsOneWidget);
      }
    });

    testWidgets('아무것도 고르지 않으면 응답 보내기가 꺼져 있다', (tester) async {
      await openSheet(tester);

      expect(sendButton(tester).onPressed, isNull);
    });

    testWidgets('미정을 고르고 응답 보내기를 누르면 미정을 돌려주며 닫힌다', (tester) async {
      await openSheet(tester);

      await tester.tap(find.text('아직 모르겠어요'));
      await tester.pump();
      await tester.tap(find.text('응답 보내기'));
      await tester.pumpAndSettle();

      expect(closed, isTrue);
      expect(sent, ScheduleResponseStatus.undecided);
    });

    testWidgets('이미 보낸 답은 골라진 채로 열리고, 같은 답이면 응답 보내기가 꺼져 있다', (tester) async {
      await openSheet(tester, initialOption: ScheduleResponseStatus.attending);

      expect(sendButton(tester).onPressed, isNull);

      await tester.tap(find.text('이번엔 불참할게요'));
      await tester.pump();

      expect(sendButton(tester).onPressed, isNotNull);
    });

    testWidgets('시트 바깥을 눌러 닫으면 아무 답도 돌려주지 않는다', (tester) async {
      await openSheet(tester);

      await tester.tap(find.text('참석할게요'));
      await tester.pump();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(closed, isTrue);
      expect(sent, isNull);
    });
  });
}
