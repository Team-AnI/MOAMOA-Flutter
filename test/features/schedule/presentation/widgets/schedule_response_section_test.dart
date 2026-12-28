import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/core/widgets/moa_profile_avatar.dart';
import 'package:moamoa/features/schedule/presentation/schedule_responder.dart';
import 'package:moamoa/features/schedule/presentation/widgets/schedule_response_section.dart';

void main() {
  Future<void> pumpSection(
    WidgetTester tester, {
    List<ScheduleResponder>? attendees,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScheduleResponseSection(
            attendingCount: 5,
            notAttendingCount: 1,
            undecidedCount: 1,
            noResponseCount: 1,
            attendees: attendees,
          ),
        ),
      ),
    );
  }

  List<ScheduleResponder> responders(int count) => [
    for (var i = 0; i < count; i++)
      ScheduleResponder(userName: '구성원$i', profileColor: ProfileColor.blue),
  ];

  group(ScheduleResponseSection, () {
    testWidgets('응답한 인원과 전체 인원, 응답별 인원을 보여준다', (tester) async {
      await pumpSection(tester);

      expect(find.text('7/8명 응답'), findsOneWidget);
      for (final label in ['참석', '불참', '미정', '미응답']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('5'), findsOneWidget);
      expect(find.text('1'), findsNWidgets(3));
    });

    testWidgets('참석자를 넘기지 않으면(구성원 화면) 프로필 줄을 보여주지 않는다', (tester) async {
      await pumpSection(tester);

      expect(find.byType(MoaProfileAvatar), findsNothing);
    });

    testWidgets('참석자를 넘기면(관리자 화면) 참석자마다 프로필을 보여준다', (tester) async {
      await pumpSection(tester, attendees: responders(5));

      expect(find.byType(MoaProfileAvatar), findsNWidgets(5));
      expect(find.textContaining('+'), findsNothing);
    });

    testWidgets('참석자가 7명이면 프로필은 6명까지 보여주고 나머지는 +1 로 보여준다', (tester) async {
      await pumpSection(tester, attendees: responders(7));

      expect(find.byType(MoaProfileAvatar), findsNWidgets(6));
      expect(find.text('+1'), findsOneWidget);
    });
  });
}
