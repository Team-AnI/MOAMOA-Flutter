import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/features/vote/presentation/vote_create_form.dart';
import 'package:moamoa/features/vote/presentation/vote_format.dart';
import 'package:moamoa/features/vote/presentation/vote_slot_interval.dart';
import 'package:moamoa/features/vote/presentation/vote_time_range.dart';
import 'package:moamoa/features/vote/presentation/widgets/vote_create_view.dart';
import 'package:moamoa/features/vote/presentation/widgets/vote_date_sheet.dart';
import 'package:moamoa/features/vote/presentation/widgets/vote_field.dart';
import 'package:moamoa/features/vote/presentation/widgets/vote_time_sheet.dart';

import '../../fakes/time_zone_gap.dart';

/// 화면을 쓰는 쪽 대신 콜백으로 받은 값을 기록하고 입력값에 반영합니다.
class _Calls {
  final titles = <String>[];
  final dates = <List<DateTime>>[];
  final timeRanges = <VoteTimeRange>[];
  final deadlines = <DateTime>[];
  var submits = 0;
}

/// 콜백을 받으면 입력값을 바꿔 다시 그립니다. 시작 버튼을 누르면 빈 항목 오류를 켭니다.
class _Host extends StatefulWidget {
  const _Host({
    required this.initialForm,
    required this.submitting,
    required this.calls,
  });

  final VoteCreateForm initialForm;
  final bool submitting;
  final _Calls calls;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late VoteCreateForm _form = widget.initialForm;

  void _change(VoteCreateForm form) => setState(() => _form = form);

  @override
  Widget build(BuildContext context) {
    final calls = widget.calls;
    return VoteCreateView(
      form: _form,
      submitting: widget.submitting,
      onTitleChanged: (title) {
        calls.titles.add(title);
        _change(_form.copyWith(title: title));
      },
      onDatesChanged: (dates) {
        calls.dates.add(dates);
        _change(_form.copyWith(dates: dates));
      },
      onTimeRangeChanged: (range) {
        calls.timeRanges.add(range);
        _change(_form.copyWith(timeRange: range));
      },
      onDeadlineChanged: (deadline) {
        calls.deadlines.add(deadline);
        _change(_form.copyWith(voteDeadlineAt: deadline));
      },
      onSubmit: () {
        calls.submits++;
        _change(_form.copyWith(showErrors: true));
      },
    );
  }
}

void main() {
  late _Calls calls;

  setUp(() => calls = _Calls());

  /// 목록 화면(`/start`) 위에 만들기 화면을 띄웁니다. 화면이 닫히면 목록 문구가 보입니다.
  Future<void> pumpView(
    WidgetTester tester, {
    VoteCreateForm form = const VoteCreateForm(),
    bool submitting = false,
  }) async {
    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(
          path: '/start',
          builder: (_, _) => const Scaffold(body: Text('목록')),
        ),
        GoRoute(
          path: '/create',
          builder: (_, _) =>
              _Host(initialForm: form, submitting: submitting, calls: calls),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.push('/create');
    await tester.pumpAndSettle();
  }

  /// 후보 날짜 시트에서 다음 달([next]) 또는 이전 달로 넘깁니다.
  Future<void> moveMonth(WidgetTester tester, {required bool next}) async {
    final arrows = find.descendant(
      of: find.byType(VoteDateSheet),
      matching: find.byType(IconButton),
    );
    await tester.tap(next ? arrows.last : arrows.first);
    await tester.pumpAndSettle();
  }

  final filled = VoteCreateForm(
    title: '10월 정기 모임',
    dates: [DateTime(2026, 10, 13)],
    voteDeadlineAt: DateTime(2026, 10, 12, 23, 59),
  );

  group(VoteCreateView, () {
    final gap = timeZoneGap();
    testWidgets(
      '서머타임이 시작돼 없는 후보 시각이 있으면 후보 시간 칸에 오류 문구를 보여준다',
      (tester) async {
        final (date, hour) = gap!;
        await pumpView(
          tester,
          form: filled.copyWith(
            dates: [date],
            timeRange: VoteTimeRange(
              start: Duration(hours: hour - 1),
              end: Duration(hours: hour + 1),
            ),
          ),
        );

        expect(find.text('서머타임으로 없는 시간이 있어요. 후보 시간을 바꿔 주세요'), findsOneWidget);
      },
      // 이 기기 시간대에 서머타임이 없으면(KST·UTC) 건너뜁니다. TZ=America/New_York 로 확인합니다.
      skip: gap == null,
    );

    testWidgets('빈 입력값을 받으면 빈 항목 수와 기본 후보 시간을 보여준다', (tester) async {
      await pumpView(tester);

      expect(find.text('3개 항목을 채우면 투표를 시작할 수 있어요'), findsOneWidget);
      expect(find.text('18:00 ~ 20:30 · 30분 단위'), findsOneWidget);
      expect(find.text('날짜를 골라 주세요'), findsOneWidget);
      expect(find.text('마감 일시를 골라 주세요'), findsOneWidget);
    });

    testWidgets('빈 항목이 있어도 시작하기를 누르면 onSubmit 을 부르고 오류 문구가 보인다', (
      tester,
    ) async {
      await pumpView(tester);

      await tester.tap(find.text('투표 시작하기'));
      await tester.pump();

      expect(calls.submits, 1);
      expect(find.text('일정 이름을 입력해 주세요'), findsOneWidget);
      expect(find.text('후보 날짜를 하나 이상 골라 주세요'), findsOneWidget);
      expect(find.text('투표 마감을 골라 주세요'), findsOneWidget);
    });

    testWidgets('일정 이름을 입력하면 onTitleChanged 로 입력한 글자를 알린다', (tester) async {
      await pumpView(tester);

      await tester.enterText(find.byType(TextField), '10월 정기 모임');
      await tester.pump();

      expect(calls.titles.last, '10월 정기 모임');
      expect(find.text('2개 항목을 채우면 투표를 시작할 수 있어요'), findsOneWidget);
    });

    testWidgets('이름이 채워진 입력값을 받으면 이름 칸에 그 이름을 보여준다', (tester) async {
      await pumpView(tester, form: filled);

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        '10월 정기 모임',
      );
    });

    testWidgets('일정 이름은 50자를 넘겨 입력해도 50자까지만 알린다', (tester) async {
      await pumpView(tester);

      await tester.enterText(find.byType(TextField), '가' * 51);
      await tester.pump();

      expect(calls.titles.last, '가' * 50);
    });

    testWidgets('후보 날짜 시트에서 다음 달 두 날짜를 고르고 완료하면 오름차순으로 알리고 칸에 보여준다', (
      tester,
    ) async {
      final now = DateTime.now();
      final first = DateTime(now.year, now.month + 1, 13);
      final second = DateTime(now.year, now.month + 1, 14);
      await pumpView(tester);

      await tester.tap(find.text('날짜를 골라 주세요'));
      await tester.pumpAndSettle();
      await moveMonth(tester, next: true);
      await tester.tap(find.text('14'));
      await tester.tap(find.text('13'));
      await tester.pump();

      expect(find.text('2일 선택'), findsOneWidget);
      await tester.tap(find.text('2일 선택 완료'));
      await tester.pumpAndSettle();

      expect(calls.dates.single, [first, second]);
      expect(
        find.text('${first.shortDateLabel} · ${second.shortDateLabel}'),
        findsOneWidget,
      );
    });

    testWidgets('후보 날짜 시트에서 칩을 누르면 그 날짜를 뺀다', (tester) async {
      final now = DateTime.now();
      final picked = DateTime(now.year, now.month + 1, 13);
      await pumpView(tester);

      await tester.tap(find.text('날짜를 골라 주세요'));
      await tester.pumpAndSettle();
      await moveMonth(tester, next: true);
      await tester.tap(find.text('13'));
      await tester.pump();
      await tester.tap(find.text(picked.shortDateLabel));
      await tester.pump();

      expect(find.text(picked.shortDateLabel), findsNothing);
      expect(find.text('날짜를 골라 주세요'), findsWidgets); // 칸 문구 + 비활성 완료 버튼
    });

    testWidgets('후보 날짜 시트에서 지난 달 날짜를 누르면 고르지 않는다', (tester) async {
      await pumpView(tester);

      await tester.tap(find.text('날짜를 골라 주세요'));
      await tester.pumpAndSettle();
      await moveMonth(tester, next: false);
      await tester.tap(find.text('15'));
      await tester.pump();

      expect(find.textContaining('일 선택'), findsNothing);
    });

    testWidgets('후보 날짜 시트를 그냥 닫으면 아무것도 알리지 않는다', (tester) async {
      await pumpView(tester);

      await tester.tap(find.text('날짜를 골라 주세요'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10)); // 시트 바깥(어두운 배경)
      await tester.pumpAndSettle();

      expect(calls.dates, isEmpty);
    });

    testWidgets('후보 시간 시트에서 1시간 간격을 고르고 적용하면 바뀐 범위를 알린다', (tester) async {
      await pumpView(tester);

      await tester.tap(find.text('18:00 ~ 20:30 · 30분 단위'));
      await tester.pumpAndSettle();
      expect(find.text('18:00부터 20:30까지 5칸으로 투표해요'), findsOneWidget);

      await tester.tap(find.text('1시간'));
      await tester.pump();
      expect(find.text('18:00부터 20:30까지 3칸으로 투표해요'), findsOneWidget);

      await tester.tap(find.text('적용'));
      await tester.pumpAndSettle();

      expect(calls.timeRanges.single.interval, VoteSlotInterval.oneHour);
      expect(find.text('18:00 ~ 20:30 · 1시간 단위'), findsOneWidget);
    });

    testWidgets('투표 마감에서 날짜와 시간을 차례로 확인하면 고른 일시를 알린다', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final today = DateUtils.dateOnly(DateTime.now());
      await pumpView(tester);

      await tester.tap(find.text('마감 일시를 골라 주세요'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(
        calls.deadlines.single,
        today.add(const Duration(hours: 23, minutes: 59)),
      );
    });

    testWidgets('너비 320 에서 글자를 2배로 키워도 빈 항목 오류 문구가 넘치지 않는다', (tester) async {
      tester.view.physicalSize = const Size(320, 1600);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpView(tester, form: const VoteCreateForm(showErrors: true));

      expect(tester.takeException(), isNull);
      expect(find.text('후보 날짜를 하나 이상 골라 주세요'), findsOneWidget);
    });

    testWidgets('마감이 지난 입력값을 받으면 마감 칸에 오류 문구를 보여준다', (tester) async {
      await pumpView(tester, form: filled.copyWith(deadlinePassed: true));

      expect(find.text('투표 마감은 지금 이후로 골라 주세요'), findsOneWidget);
    });

    testWidgets('목록에서 연 화면은 상단 뒤로 버튼으로 닫힌다', (tester) async {
      await pumpView(tester);

      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();

      expect(find.text('목록'), findsOneWidget);
    });

    testWidgets('만드는 중에는 시스템 뒤로가기로 화면을 닫지 않는다', (tester) async {
      await pumpView(tester, form: filled, submitting: true);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(VoteCreateView), findsOneWidget);
    });

    testWidgets('만드는 중에는 상단 뒤로 버튼으로도 화면을 닫지 않는다', (tester) async {
      await pumpView(tester, form: filled, submitting: true);

      await tester.tap(find.byType(IconButton), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.byType(VoteCreateView), findsOneWidget);
    });

    testWidgets('만드는 중에는 시작하기를 눌러도 onSubmit 을 부르지 않는다', (tester) async {
      await pumpView(tester, form: filled, submitting: true);

      await tester.tap(find.text('투표 시작하기'), warnIfMissed: false);
      await tester.pump();

      expect(calls.submits, 0);
    });

    for (final (index, label) in [(1, '후보 날짜'), (2, '후보 시간'), (3, '투표 마감')]) {
      testWidgets('만드는 중에는 "$label" 칸을 눌러도 입력 창을 열지 않는다', (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await pumpView(tester, form: filled, submitting: true);

        await tester.tap(find.byType(VoteField).at(index));
        await tester.pumpAndSettle();

        expect(find.byType(BottomSheet), findsNothing);
        expect(find.byType(DatePickerDialog), findsNothing);
      });
    }
  });

  group(VoteTimeSheet, () {
    testWidgets('종료가 시작보다 늦지 않으면 오류 문구를 보여주고 적용할 수 없다', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: VoteTimeSheet(
              initialRange: VoteTimeRange(
                end: Duration(hours: 17, minutes: 30),
              ),
            ),
          ),
        ),
      );

      expect(find.text('종료 시간은 시작 시간보다 늦어야 해요'), findsOneWidget);
      final apply = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, '적용'),
      );
      expect(apply.onPressed, isNull);
    });

    testWidgets('종료를 24:00 으로 두면 23:30 까지 후보로 만들 수 있다', (tester) async {
      await pumpView(
        tester,
        form: const VoteCreateForm(
          timeRange: VoteTimeRange(
            start: Duration(hours: 23),
            end: Duration(hours: 24),
          ),
        ),
      );

      await tester.tap(find.text('23:00 ~ 24:00 · 30분 단위'));
      await tester.pumpAndSettle();

      expect(find.text('24:00'), findsOneWidget);
      expect(find.text('23:00부터 24:00까지 2칸으로 투표해요'), findsOneWidget);
    });

    testWidgets('30분 간격에 맞지 않는 시각이 들어와도 오류 없이 열린다', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: VoteTimeSheet(
              initialRange: VoteTimeRange(
                start: Duration(hours: 18, minutes: 10),
                end: Duration(hours: 20, minutes: 40),
              ),
            ),
          ),
        ),
      );

      // 목록에 없는 값이면 음수 칸이 아니라 맨 위(0:00)를 가리킵니다.
      final wheel = tester.widget<ListWheelScrollView>(
        find.byType(ListWheelScrollView).first,
      );
      expect(
        (wheel.controller! as FixedExtentScrollController).selectedItem,
        0,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
