import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/features/attendance/presentation/attendance_member_item.dart';
import 'package:moamoa/features/attendance/presentation/attendance_status_option.dart';
import 'package:moamoa/features/attendance/presentation/widgets/attendance_manage_view.dart';

void main() {
  const members = [
    AttendanceMemberItem(
      memberId: 3,
      userName: '김도윤',
      profileColor: ProfileColor.lightBlue,
      status: AttendanceStatusOption.present,
    ),
    AttendanceMemberItem(
      memberId: 5,
      userName: '박지훈',
      profileColor: ProfileColor.blue,
      status: AttendanceStatusOption.late,
    ),
    AttendanceMemberItem(
      memberId: 7,
      userName: '오세준',
      profileColor: ProfileColor.gray,
      status: AttendanceStatusOption.absent,
    ),
    AttendanceMemberItem(
      memberId: 9,
      userName: null,
      profileColor: ProfileColor.gray,
      status: null,
    ),
  ];

  late List<(int, AttendanceStatusOption)> picks;

  setUp(() => picks = []);

  Future<void> pumpView(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AttendanceManageView(
          scheduleTitle: '스터디 회식',
          scheduleDateLabel: '9월 9일(수)',
          members: members,
          onStatusPicked: (member, status) =>
              picks.add((member.memberId, status)),
        ),
      ),
    );
  }

  /// [name] 구성원 줄에서 [label] 칩을 찾습니다.
  Finder chipOf(String name, String label) => find.descendant(
    of: find.ancestor(of: find.text(name), matching: find.byType(Row)).first,
    matching: find.text(label),
  );

  group(AttendanceManageView, () {
    testWidgets('받은 일정 날짜 문구와 이름, 상태별 인원(출석·지각·결석·미체크)을 보여준다', (tester) async {
      await pumpView(tester);

      expect(find.text('9월 9일(수) 스터디 회식'), findsOneWidget);
      expect(find.text('미체크'), findsOneWidget);
      // 인원 칸 숫자: 출석 1, 지각 1, 결석 1, 미체크 1
      expect(find.text('1'), findsNWidgets(4));
    });

    testWidgets('이름이 없는 구성원은 이름 미설정으로 보여준다', (tester) async {
      await pumpView(tester);

      expect(find.text('이름 미설정'), findsOneWidget);
    });

    testWidgets('고르지 않은 칩을 누르면 그 구성원과 고른 상태를 알린다', (tester) async {
      await pumpView(tester);

      await tester.tap(chipOf('김도윤', '결석'));
      await tester.pump();

      expect(picks, [(3, AttendanceStatusOption.absent)]);
    });

    testWidgets('이미 고른 칩을 다시 누르면 알리지 않는다', (tester) async {
      await pumpView(tester);

      await tester.tap(chipOf('박지훈', '지각'));
      await tester.pump();

      expect(picks, isEmpty);
    });

    testWidgets('미체크 구성원도 칩을 눌러 출석으로 체크할 수 있다', (tester) async {
      await pumpView(tester);

      await tester.tap(chipOf('이름 미설정', '출석'));
      await tester.pump();

      expect(picks, [(9, AttendanceStatusOption.present)]);
    });
  });
}
