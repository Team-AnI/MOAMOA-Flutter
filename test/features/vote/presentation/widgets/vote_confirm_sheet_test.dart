import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/presentation/schedule_format.dart';
import 'package:moamoa/features/vote/domain/entities/vote_candidate.dart';
import 'package:moamoa/features/vote/presentation/widgets/vote_confirm_sheet.dart';

import '../../fakes/vote_fixtures.dart';

void main() {
  VoteCandidate candidate(int day, int count) => VoteCandidate(
    meetingTime: DateTime(voteYear, 10, day, 19),
    availableCount: count,
    selectedByMe: false,
  );

  Future<void> pumpSheet(
    WidgetTester tester,
    List<VoteCandidate> candidates,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: VoteConfirmSheet(candidates: candidates)),
      ),
    );
  }

  group(VoteConfirmSheet, () {
    testWidgets('맨 위 후보에만 가장 많음을 붙이고 나머지는 가능 인원만 보여준다', (tester) async {
      await pumpSheet(tester, [candidate(14, 7), candidate(13, 5)]);

      expect(
        find.text(DateTime(voteYear, 10, 14, 19).fieldLabel),
        findsOneWidget,
      );
      expect(find.text('7명 가능 · 가장 많음'), findsOneWidget);
      expect(find.text('5명 가능'), findsOneWidget);
      expect(find.text('확정하면 다른 시간으로 바꿀 수 없어요.'), findsOneWidget);
    });

    testWidgets('맨 위 후보도 가능 인원이 0명이면 가장 많음을 붙이지 않는다', (tester) async {
      await pumpSheet(tester, [candidate(14, 0)]);

      expect(find.text('0명 가능'), findsOneWidget);
      expect(find.textContaining('가장 많음'), findsNothing);
    });

    testWidgets('후보가 없으면 확정 버튼이 눌리지 않는다', (tester) async {
      await pumpSheet(tester, const []);

      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, '이 시간으로 확정'),
      );
      expect(button.onPressed, isNull);
    });
  });
}
