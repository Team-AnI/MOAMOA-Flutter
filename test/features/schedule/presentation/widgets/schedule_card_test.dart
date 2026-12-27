import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule.dart';
import 'package:moamoa/features/schedule/domain/entities/schedule_status.dart';
import 'package:moamoa/features/schedule/presentation/widgets/schedule_card.dart';

void main() {
  final nextWeek = DateTime.now().add(const Duration(days: 7));
  final schedule = Schedule(
    id: 1,
    title: '정기 러닝',
    startAt: DateTime(nextWeek.year, nextWeek.month, nextWeek.day, 19),
    location: '반포 한강공원',
  );

  Future<void> pumpCard(WidgetTester tester, Schedule schedule) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ScheduleCard(schedule: schedule),
          ),
        ),
      ),
    );
  }

  /// 카드 왼쪽 날짜 배지의 크기입니다. 배지 위쪽의 월 글자로 찾습니다.
  Size badgeSize(WidgetTester tester) => tester.getSize(
    find
        .ancestor(
          of: find.text('${schedule.startAt.month}월'),
          matching: find.byType(Container),
        )
        .first,
  );

  group(ScheduleCard, () {
    for (final status in [ScheduleStatus.scheduled, ScheduleStatus.voting]) {
      testWidgets('${status.name} 일정은 기본 글자 크기에서 날짜 배지가 Figma 와 같은 60×64 이다', (
        tester,
      ) async {
        await pumpCard(tester, schedule.copyWith(status: status));

        expect(badgeSize(tester), const Size(60, 64));
      });

      for (final width in [393.0, 320.0]) {
        testWidgets(
          '${status.name} 일정은 너비 $width 에서 글자를 2배로 키우면 날짜 배지 높이가 글자에 맞춰 늘어나고 넘치지 않는다',
          (tester) async {
            tester.view.physicalSize = Size(width, 852);
            tester.view.devicePixelRatio = 1;
            tester.platformDispatcher.textScaleFactorTestValue = 2;
            addTearDown(tester.view.reset);
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );

            await pumpCard(tester, schedule.copyWith(status: status));

            expect(tester.takeException(), isNull);
            final size = badgeSize(tester);
            expect(size.width, 60);
            expect(size.height, greaterThan(64));
          },
        );
      }
    }

    testWidgets('글자를 2배로 키워도 "투표" 글자가 배지 안에 모두 들어간다', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpCard(tester, schedule.copyWith(status: ScheduleStatus.voting));

      final badge = tester.getRect(
        find
            .ancestor(of: find.text('투표'), matching: find.byType(Container))
            .first,
      );
      final label = tester.getRect(find.text('투표'));
      expect(badge.contains(label.topLeft), isTrue);
      expect(badge.contains(label.bottomRight - const Offset(1, 1)), isTrue);
    });
  });
}
