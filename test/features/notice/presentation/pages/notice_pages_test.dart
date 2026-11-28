import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/core/widgets/moa_profile_avatar.dart';
import 'package:moamoa/features/group/domain/repositories/group_repository.dart';
import 'package:moamoa/features/notice/domain/entities/notice.dart';
import 'package:moamoa/features/notice/domain/entities/notice_author.dart';
import 'package:moamoa/features/notice/domain/entities/notice_detail_request.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/features/notice/domain/entities/notice_read_member.dart';
import 'package:moamoa/features/notice/domain/entities/notice_reads.dart';
import 'package:moamoa/features/notice/presentation/notice_routes.dart';
import 'package:moamoa/features/notice/presentation/pages/notice_detail_page.dart';
import 'package:moamoa/features/notice/presentation/pages/notice_list_page.dart';
import 'package:moamoa/features/notice/presentation/pages/notice_write_page.dart';
import 'package:moamoa/features/notice/presentation/providers/notice_providers.dart';
import 'package:moamoa/features/notice/presentation/widgets/notice_reads_view.dart';

import '../../fakes/fake_group_my_role.dart';
import '../../fakes/fake_notice_repository.dart';

void main() {
  /// 진행 표시가 계속 돌아 pumpAndSettle 이 끝나지 않을 때, 닫는 전환 애니메이션까지 진행합니다.
  /// 한 번에 시간을 크게 건너뛰면 애니메이션이 시작도 못 하므로 시작, 경과, 마무리 순으로 그립니다.
  Future<void> pumpFrames(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
  }

  Future<void> pumpPage(
    WidgetTester tester,
    FakeNoticeRepository repository,
    Widget page, {
    FakeGroupMyRole? myRole,
  }) {
    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          noticeRepositoryProvider.overrideWithValue(repository),
          (myRole ?? FakeGroupMyRole()).override,
        ],
        retry: (_, _) => null,
        child: MaterialApp(home: page),
      ),
    );
  }

  /// 뒤로 갈 수 있도록 이전 화면 위에 [page] 를 띄웁니다.
  Future<void> pumpPushedPage(
    WidgetTester tester,
    FakeNoticeRepository repository,
    Widget page, {
    FakeGroupMyRole? myRole,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noticeRepositoryProvider.overrideWithValue(repository),
          (myRole ?? FakeGroupMyRole()).override,
        ],
        retry: (_, _) => null,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => page)),
                child: const Text('이전 화면'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('이전 화면'));
    await tester.pumpAndSettle();
  }

  group(NoticeListPage, () {
    const page = NoticeListPage(meetingId: 1);

    testWidgets('공지 목록을 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(notices: [buildNotice(1, title: '10월 회비 안내')]),
        page,
      );
      await tester.pumpAndSettle();

      expect(find.text('10월 회비 안내'), findsOneWidget);
    });

    testWidgets('공지마다 작성자 이름과 작성 시각을 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [
            Notice(
              id: 1,
              title: '10월 회비 안내',
              createdAt: DateTime.now().subtract(const Duration(days: 1)),
              author: const NoticeAuthor(memberId: 3, userName: '김모아'),
            ),
          ],
        ),
        page,
      );
      await tester.pumpAndSettle();

      expect(find.text('김모아 · 1일 전'), findsOneWidget);
    });

    testWidgets('오래된 공지는 작성 시각을 개월·년 단위로 보여준다', (tester) async {
      final now = DateTime.now();
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [
            Notice(
              id: 2,
              title: '석 달 전 공지',
              content: '내용',
              createdAt: now.subtract(const Duration(days: 95)),
            ),
            Notice(
              id: 1,
              title: '이 년 전 공지',
              content: '내용',
              createdAt: now.subtract(const Duration(days: 800)),
            ),
          ],
        ),
        page,
      );
      await tester.pumpAndSettle();

      expect(find.text('3개월 전'), findsOneWidget);
      expect(find.text('2년 전'), findsOneWidget);
    });

    // 예외처리 4-2
    testWidgets('공지가 없으면 관리자에게는 작성 버튼을 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(),
        page,
        myRole: FakeGroupMyRole.admin(),
      );
      await tester.pumpAndSettle();

      expect(find.text('아직 등록된 공지가 없어요'), findsOneWidget);
      expect(find.text('공지 작성하기'), findsOneWidget);
      expect(find.text('첫 공지를 작성해 보세요'), findsOneWidget);
      expect(find.byTooltip('공지 작성'), findsOneWidget);
    });

    testWidgets('공지가 없으면 일반 구성원에게는 작성 버튼을 보여주지 않는다', (tester) async {
      await pumpPage(tester, FakeNoticeRepository(), page);
      await tester.pumpAndSettle();

      expect(find.text('아직 등록된 공지가 없어요'), findsOneWidget);
      expect(find.text('첫 공지를 작성해 보세요'), findsNothing);
      expect(find.text('공지 작성하기'), findsNothing);
      expect(find.byTooltip('공지 작성'), findsNothing);
    });

    testWidgets('공지가 없어도 당겨서 새로고침할 수 있다', (tester) async {
      final repository = FakeNoticeRepository();
      await pumpPage(tester, repository, page);
      await tester.pumpAndSettle();
      expect(repository.getNoticesCallCount, 1);

      await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
      await tester.pumpAndSettle();

      expect(repository.getNoticesCallCount, 2);
    });

    testWidgets('관리자에게는 공지마다 읽은 수를 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [buildNotice(1, readCount: 6, totalCount: 8)],
        ),
        page,
        myRole: FakeGroupMyRole.admin(),
      );
      await tester.pumpAndSettle();

      expect(find.text('읽음 6/8'), findsOneWidget);
    });

    testWidgets('일반 구성원에게는 읽은 수를 보여주지 않는다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [buildNotice(1, readCount: 6, totalCount: 8)],
        ),
        page,
      );
      await tester.pumpAndSettle();

      expect(find.text('읽음 6/8'), findsNothing);
    });

    testWidgets('아직 안 읽은 구성원이 있으면 읽은 수를 굵은 파란색으로 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [buildNotice(1, readCount: 6, totalCount: 8)],
        ),
        page,
        myRole: FakeGroupMyRole.admin(),
      );
      await tester.pumpAndSettle();

      final text = tester.widget<Text>(find.text('읽음 6/8'));
      expect(text.style?.color, MoaColors.accentText);
      expect(text.style?.fontWeight, FontWeight.w600);
    });

    testWidgets('모두 읽었으면 읽은 수를 회색으로 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [buildNotice(1, readCount: 8, totalCount: 8)],
        ),
        page,
        myRole: FakeGroupMyRole.admin(),
      );
      await tester.pumpAndSettle();

      final text = tester.widget<Text>(find.text('읽음 8/8'));
      expect(text.style?.color, MoaColors.textTertiary);
      expect(text.style?.fontWeight, FontWeight.w400);
    });
  });

  group(NoticeWritePage, () {
    const page = NoticeWritePage(meetingId: 1);

    // 예외처리 4-1
    testWidgets('필수값이 빠진 채 등록하면 빠진 항목을 안내하고 등록하지 않는다', (tester) async {
      final repository = FakeNoticeRepository();
      await pumpPage(tester, repository, page);

      await tester.tap(find.text('공지 등록'));
      await tester.pumpAndSettle();

      expect(find.text('공지 제목을 입력해주세요'), findsOneWidget);
      expect(find.text('공지 내용을 입력해주세요'), findsOneWidget);
      expect(repository.notices, isEmpty);
    });

    testWidgets('빠진 항목을 입력하면 해당 안내가 사라진다', (tester) async {
      await pumpPage(tester, FakeNoticeRepository(), page);
      await tester.tap(find.text('공지 등록'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, '10월 회비 안내');
      await tester.pumpAndSettle();

      expect(find.text('공지 제목을 입력해주세요'), findsNothing);
      expect(find.text('공지 내용을 입력해주세요'), findsOneWidget);
    });

    // 예외처리 4-3
    testWidgets('등록에 실패하면 작성한 내용을 유지하고 다시 시도를 안내한다', (tester) async {
      final repository = FakeNoticeRepository()
        ..error = const ApiException(code: ApiErrorCode.network);
      await pumpPage(tester, repository, page);

      await tester.enterText(find.byType(TextField).first, '10월 회비 안내');
      await tester.enterText(find.byType(TextField).last, '10일까지 납부');
      await tester.tap(find.text('공지 등록'));
      await tester.pumpAndSettle();

      expect(find.text('네트워크 연결을 확인해주세요.'), findsOneWidget);
      expect(find.text('다시 시도'), findsOneWidget);
      expect(find.text('10월 회비 안내'), findsOneWidget);
      expect(find.text('10일까지 납부'), findsOneWidget);
    });

    String enteredTitle(WidgetTester tester) =>
        tester.widget<TextField>(find.byType(TextField).first).controller!.text;

    testWidgets('제목을 50자까지 입력하면 모두 입력된다', (tester) async {
      await pumpPage(tester, FakeNoticeRepository(), page);

      await tester.enterText(find.byType(TextField).first, '가' * 50);
      await tester.pump();

      expect(enteredTitle(tester).length, 50);
    });

    testWidgets('제목을 51자 이상 입력하면 50자까지만 남는다', (tester) async {
      await pumpPage(tester, FakeNoticeRepository(), page);

      await tester.enterText(find.byType(TextField).first, '가' * 55);
      await tester.pump();

      expect(enteredTitle(tester).length, 50);
    });

    testWidgets('제목 입력칸 아래에 현재 글자 수를 최대 50자와 함께 보여준다', (tester) async {
      await pumpPage(tester, FakeNoticeRepository(), page);

      await tester.enterText(find.byType(TextField).first, '10월 회비 안내');
      await tester.pump();

      expect(find.text('9/50'), findsOneWidget);
    });

    testWidgets('내용은 50자를 넘겨도 제한 없이 입력된다', (tester) async {
      await pumpPage(tester, FakeNoticeRepository(), page);

      await tester.enterText(find.byType(TextField).last, '가' * 120);
      await tester.pump();

      final content = tester
          .widget<TextField>(find.byType(TextField).last)
          .controller!
          .text;
      expect(content.length, 120);
    });

    testWidgets('작성 화면의 공지 등록 버튼은 입력 전에도 누를 수 있다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(),
        const NoticeWritePage(meetingId: 1),
      );

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNotNull);
    });
  });

  group('작성·수정 중 닫기', () {
    const writePage = NoticeWritePage(meetingId: 1);

    testWidgets('입력한 내용이 없으면 확인 없이 바로 닫는다', (tester) async {
      await pumpPushedPage(tester, FakeNoticeRepository(), writePage);

      await tester.tap(find.byTooltip('닫기'));
      await tester.pumpAndSettle();

      expect(find.byType(NoticeWritePage), findsNothing);
      expect(find.text('작성을 취소할까요?'), findsNothing);
    });

    testWidgets('입력한 내용이 있으면 닫기 전에 취소할지 묻는다', (tester) async {
      await pumpPushedPage(tester, FakeNoticeRepository(), writePage);
      await tester.enterText(find.byType(TextField).first, '10월 회비 안내');
      await tester.pump();

      await tester.tap(find.byTooltip('닫기'));
      await tester.pumpAndSettle();

      expect(find.text('작성을 취소할까요?'), findsOneWidget);
      expect(find.byType(NoticeWritePage), findsOneWidget);
    });

    testWidgets('취소할지 물을 때 계속 작성을 누르면 입력한 내용이 그대로 남는다', (tester) async {
      await pumpPushedPage(tester, FakeNoticeRepository(), writePage);
      await tester.enterText(find.byType(TextField).first, '10월 회비 안내');
      await tester.pump();
      await tester.tap(find.byTooltip('닫기'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('계속 작성'));
      await tester.pumpAndSettle();

      expect(find.byType(NoticeWritePage), findsOneWidget);
      expect(find.text('10월 회비 안내'), findsOneWidget);
    });

    testWidgets('취소할지 물을 때 나가기를 누르면 화면을 닫는다', (tester) async {
      await pumpPushedPage(tester, FakeNoticeRepository(), writePage);
      await tester.enterText(find.byType(TextField).first, '10월 회비 안내');
      await tester.pump();
      await tester.tap(find.byTooltip('닫기'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('나가기'));
      await tester.pumpAndSettle();

      expect(find.byType(NoticeWritePage), findsNothing);
    });

    testWidgets('기기의 뒤로 가기도 입력한 내용이 있으면 취소할지 묻는다', (tester) async {
      await pumpPushedPage(tester, FakeNoticeRepository(), writePage);
      await tester.enterText(find.byType(TextField).first, '10월 회비 안내');
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('작성을 취소할까요?'), findsOneWidget);
      expect(find.byType(NoticeWritePage), findsOneWidget);
    });

    testWidgets('등록에 성공하면 취소할지 묻지 않고 화면을 닫는다', (tester) async {
      final repository = FakeNoticeRepository();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: Text('이전 화면')),
          ),
          GoRoute(path: '/write', builder: (_, _) => writePage),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
          retry: (_, _) => null,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      unawaited(router.push('/write'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '10월 회비 안내');
      await tester.enterText(find.byType(TextField).last, '10일까지 납부');
      await tester.pump();

      await tester.tap(find.text('공지 등록'));
      await tester.pumpAndSettle();

      expect(find.text('작성을 취소할까요?'), findsNothing);
      expect(find.byType(NoticeWritePage), findsNothing);
      expect(find.text('이전 화면'), findsOneWidget);
      expect(repository.notices, hasLength(1));
    });

    /// 등록 버튼을 눌러, 요청이 끝나지 않고 진행 중인 상태를 만듭니다.
    Future<FakeNoticeRepository> startSubmitting(WidgetTester tester) async {
      final repository = FakeNoticeRepository()..createGate = Completer<void>();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: Text('이전 화면')),
          ),
          GoRoute(path: '/write', builder: (_, _) => writePage),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
          retry: (_, _) => null,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      unawaited(router.push('/write'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '10월 회비 안내');
      await tester.enterText(find.byType(TextField).last, '10일까지 납부');
      await tester.pump();
      await tester.tap(find.text('공지 등록'));
      await tester.pump();
      return repository;
    }

    testWidgets('등록 요청 중에는 닫기를 눌러도 확인창이 열리지 않고 화면이 남는다', (tester) async {
      final repository = await startSubmitting(tester);

      await tester.tap(find.byTooltip('닫기'));
      await pumpFrames(tester);

      expect(find.text('작성을 취소할까요?'), findsNothing);
      expect(find.byType(NoticeWritePage), findsOneWidget);

      repository.createGate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('등록 요청 중에는 기기의 뒤로 가기를 눌러도 화면이 남는다', (tester) async {
      final repository = await startSubmitting(tester);

      await tester.binding.handlePopRoute();
      await pumpFrames(tester);

      expect(find.text('작성을 취소할까요?'), findsNothing);
      expect(find.byType(NoticeWritePage), findsOneWidget);

      repository.createGate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('등록 요청 중 닫기를 눌렀어도 등록에 성공하면 화면이 닫히고 공지는 한 번만 등록된다', (
      tester,
    ) async {
      final repository = await startSubmitting(tester);
      await tester.tap(find.byTooltip('닫기'));
      await pumpFrames(tester);

      repository.createGate!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(NoticeWritePage), findsNothing);
      expect(find.text('이전 화면'), findsOneWidget);
      expect(repository.notices, hasLength(1));
    });

    testWidgets('등록 요청 중 닫기를 눌렀어도 등록에 실패하면 오류 안내를 보여준다', (tester) async {
      final repository = await startSubmitting(tester);
      await tester.tap(find.byTooltip('닫기'));
      await pumpFrames(tester);

      repository.error = const ApiException(code: ApiErrorCode.network);
      repository.createGate!.complete();
      await tester.pumpAndSettle();

      expect(find.text('네트워크 연결을 확인해주세요.'), findsOneWidget);
    });

    testWidgets('등록 요청 중 닫기를 눌렀어도 등록에 실패하면 작성한 내용이 남은 화면에 머문다', (tester) async {
      final repository = await startSubmitting(tester);
      await tester.tap(find.byTooltip('닫기'));
      await pumpFrames(tester);

      repository.error = const ApiException(code: ApiErrorCode.network);
      repository.createGate!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(NoticeWritePage), findsOneWidget);
      expect(find.text('10월 회비 안내'), findsOneWidget);
      expect(repository.notices, isEmpty);
    });

    testWidgets('수정에 성공하면 취소할지 묻지 않고 화면을 닫고 변경한 내용이 저장된다', (tester) async {
      final repository = FakeNoticeRepository(
        notices: [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')],
      );
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: Text('이전 화면')),
          ),
          GoRoute(
            path: '/edit',
            builder: (_, _) => const NoticeWritePage(meetingId: 1, noticeId: 1),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
          retry: (_, _) => null,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      unawaited(router.push('/edit'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '11월 회비 안내');
      await tester.pump();

      await tester.tap(find.text('수정 완료'));
      await tester.pumpAndSettle();

      expect(find.text('수정을 취소할까요?'), findsNothing);
      expect(find.byType(NoticeWritePage), findsNothing);
      expect(find.text('이전 화면'), findsOneWidget);
      expect(repository.notices.single.title, '11월 회비 안내');
    });

    testWidgets('수정 화면에서 내용을 바꾸지 않았으면 확인 없이 닫는다', (tester) async {
      await pumpPushedPage(
        tester,
        FakeNoticeRepository(
          notices: [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')],
        ),
        const NoticeWritePage(meetingId: 1, noticeId: 1),
      );

      await tester.tap(find.byTooltip('닫기'));
      await tester.pumpAndSettle();

      expect(find.byType(NoticeWritePage), findsNothing);
    });

    testWidgets('수정 화면에서 공백만 바꾸고 닫으면 확인 없이 닫는다', (tester) async {
      await pumpPushedPage(
        tester,
        FakeNoticeRepository(
          notices: [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')],
        ),
        const NoticeWritePage(meetingId: 1, noticeId: 1),
      );
      await tester.enterText(find.byType(TextField).first, '10월 회비 안내 ');
      await tester.pump();

      await tester.tap(find.byTooltip('닫기'));
      await tester.pumpAndSettle();

      expect(find.byType(NoticeWritePage), findsNothing);
      expect(find.text('수정을 취소할까요?'), findsNothing);
    });

    testWidgets('수정 화면에서 내용을 바꾸고 닫으면 수정을 취소할지 묻는다', (tester) async {
      await pumpPushedPage(
        tester,
        FakeNoticeRepository(
          notices: [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')],
        ),
        const NoticeWritePage(meetingId: 1, noticeId: 1),
      );
      await tester.enterText(find.byType(TextField).first, '11월 회비 안내');
      await tester.pump();

      await tester.tap(find.byTooltip('닫기'));
      await tester.pumpAndSettle();

      expect(find.text('수정을 취소할까요?'), findsOneWidget);
    });
  });

  group('공지 수정', () {
    testWidgets('수정 화면에서도 제목을 51자 이상 입력하면 50자까지만 남는다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')],
        ),
        const NoticeWritePage(meetingId: 1, noticeId: 1),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, '가' * 55);
      await tester.pump();

      final title = tester
          .widget<TextField>(find.byType(TextField).first)
          .controller!
          .text;
      expect(title.length, 50);
    });

    testWidgets('수정 화면을 열면 기존 제목과 내용이 채워져 있다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')],
        ),
        const NoticeWritePage(meetingId: 1, noticeId: 1),
      );
      await tester.pumpAndSettle();

      expect(find.text('공지 수정'), findsOneWidget);
      expect(find.text('10월 회비 안내'), findsOneWidget);
      expect(find.text('10일까지 납부'), findsOneWidget);
    });

    testWidgets('수정 화면을 열어도 읽음 처리는 요청하지 않는다', (tester) async {
      final repository = FakeNoticeRepository(notices: [buildNotice(1)]);
      await pumpPage(
        tester,
        repository,
        const NoticeWritePage(meetingId: 1, noticeId: 1),
      );
      await tester.pumpAndSettle();

      expect(repository.readNoticeIds, isEmpty);
    });

    testWidgets('내용을 바꾸지 않으면 수정 완료 버튼을 누를 수 없다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')],
        ),
        const NoticeWritePage(meetingId: 1, noticeId: 1),
      );
      await tester.pumpAndSettle();

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('앞뒤 공백만 바꾸면 수정 완료 버튼을 누를 수 없다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')],
        ),
        const NoticeWritePage(meetingId: 1, noticeId: 1),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, '  10월 회비 안내  ');
      await tester.pump();

      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
    });

    testWidgets('내용을 바꾸면 수정 완료 버튼을 누를 수 있다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')],
        ),
        const NoticeWritePage(meetingId: 1, noticeId: 1),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, '11월 회비 안내');
      await tester.pump();

      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
    });

    testWidgets('내용을 바꿨다가 원래대로 되돌리면 수정 완료 버튼을 누를 수 없다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')],
        ),
        const NoticeWritePage(meetingId: 1, noticeId: 1),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '11월 회비 안내');
      await tester.pump();

      await tester.enterText(find.byType(TextField).first, '10월 회비 안내');
      await tester.pump();

      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
    });

    testWidgets('기존 내용을 불러오는 동안에는 로딩을 보여주고 입력·저장을 막는다', (tester) async {
      final repository = FakeNoticeRepository(
        notices: [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')],
      )..detailGate = Completer<void>();
      await pumpPage(
        tester,
        repository,
        const NoticeWritePage(meetingId: 1, noticeId: 1),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('수정 완료'), findsNothing);

      repository.detailGate!.complete();
      await tester.pumpAndSettle();

      expect(find.text('10월 회비 안내'), findsOneWidget);
      expect(find.text('수정 완료'), findsOneWidget);
    });

    testWidgets('기존 내용을 불러오지 못하면 입력칸 대신 오류를 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(),
        const NoticeWritePage(meetingId: 1, noticeId: 999),
      );
      await tester.pumpAndSettle();

      expect(find.text('삭제되었거나 존재하지 않는 공지입니다.'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('수정 완료'), findsNothing);
    });
  });

  group(NoticeDetailPage, () {
    const page = NoticeDetailPage(meetingId: 1, noticeId: 1);

    testWidgets('관리자에게는 삭제 버튼 옆에 수정 버튼을 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(notices: [buildNotice(1)]),
        page,
        myRole: FakeGroupMyRole.admin(),
      );
      await tester.pumpAndSettle();

      final edit = tester.getCenter(find.byTooltip('공지 수정'));
      final delete = tester.getCenter(find.byTooltip('공지 삭제'));
      expect(edit.dx, lessThan(delete.dx));
    });

    testWidgets('일반 구성원에게는 수정·삭제 버튼을 보여주지 않는다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(notices: [buildNotice(1)]),
        page,
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('공지 수정'), findsNothing);
      expect(find.byTooltip('공지 삭제'), findsNothing);
    });

    testWidgets('제목 · 작성일 · 내용을 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [
            Notice(
              id: 1,
              title: '회식 정산 안내',
              content: '10월 회비는 10일까지 내 주세요.',
              createdAt: DateTime(DateTime.now().year, 9, 12),
            ),
          ],
        ),
        page,
      );
      await tester.pumpAndSettle();

      expect(find.text('회식 정산 안내'), findsOneWidget);
      expect(find.text('${DateTime.now().year}년 9월 12일'), findsOneWidget);
      expect(find.text('10월 회비는 10일까지 내 주세요.'), findsOneWidget);
    });

    testWidgets('공지를 보여주면 해당 공지의 읽음 처리를 한 번 요청한다', (tester) async {
      final repository = FakeNoticeRepository(notices: [buildNotice(1)]);
      await pumpPage(tester, repository, page);
      await tester.pumpAndSettle();

      expect(repository.readNoticeIds, [1]);
    });

    testWidgets('공지를 불러오지 못하면 읽음 처리를 요청하지 않는다', (tester) async {
      final repository = FakeNoticeRepository(notices: [buildNotice(1)])
        ..error = const ApiException(
          code: ApiErrorCode.unknown,
          message: '잠시 후 다시 시도해주세요.',
        );
      await pumpPage(tester, repository, page);
      await tester.pumpAndSettle();

      expect(repository.readNoticeIds, isEmpty);
    });

    testWidgets('읽음 처리가 실패해도 공지를 그대로 보여준다', (tester) async {
      final repository = FakeNoticeRepository(
        notices: [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')],
      )..readError = Exception('시간 초과');
      await pumpPage(tester, repository, page);
      await tester.pumpAndSettle();

      expect(find.text('10월 회비 안내'), findsOneWidget);
      expect(find.text('10일까지 납부'), findsOneWidget);
    });

    testWidgets('수정 후 상세를 다시 불러와도 읽음 처리는 다시 요청하지 않는다', (tester) async {
      final repository = FakeNoticeRepository(notices: [buildNotice(1)]);
      await pumpPage(tester, repository, page, myRole: FakeGroupMyRole.admin());
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(NoticeDetailPage)),
      );

      container.invalidate(
        noticeDetailProvider(
          const NoticeDetailRequest(meetingId: 1, noticeId: 1),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.readNoticeIds, [1]);
    });

    testWidgets('공지를 불러오는 사이 화면을 나가면 읽음 처리를 요청하지 않는다', (tester) async {
      final repository = FakeNoticeRepository(notices: [buildNotice(1)])
        ..detailGate = Completer<void>();
      await pumpPage(tester, repository, page);
      await tester.pump();

      // 응답이 오기 전에 화면을 닫습니다.
      await tester.pumpWidget(const SizedBox());
      repository.detailGate!.complete();
      await tester.pumpAndSettle();

      expect(repository.readNoticeIds, isEmpty);
    });

    testWidgets('작성자의 프로필 동그라미와 이름을 작성일과 함께 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [
            Notice(
              id: 1,
              title: '회식 정산 안내',
              content: '내용',
              createdAt: DateTime(2026, 9, 12),
              author: const NoticeAuthor(
                memberId: 3,
                userName: '김모아',
                profileColor: ProfileColor.dark,
              ),
            ),
          ],
        ),
        page,
      );
      await tester.pumpAndSettle();

      final avatar = tester.widget<MoaProfileAvatar>(
        find.byType(MoaProfileAvatar),
      );
      expect(avatar.userName, '김모아');
      expect(avatar.color, ProfileColor.dark);
      expect(find.text('김모아 · 2026년 9월 12일'), findsOneWidget);
    });

    testWidgets('작성자를 받지 못한 공지는 프로필 동그라미 없이 작성일만 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [
            Notice(
              id: 1,
              title: '회식 정산 안내',
              content: '내용',
              createdAt: DateTime(2026, 9, 12),
            ),
          ],
        ),
        page,
      );
      await tester.pumpAndSettle();

      expect(find.byType(MoaProfileAvatar), findsNothing);
      expect(find.text('2026년 9월 12일'), findsOneWidget);
    });

    group(NoticeReadsView, () {
      NoticeReadMember reader(int id) =>
          NoticeReadMember(memberId: id, userName: '구성원$id');

      Finder avatarsInReads() => find.descendant(
        of: find.byType(NoticeReadsView),
        matching: find.byType(MoaProfileAvatar),
      );

      testWidgets('읽은 수와 읽은 구성원 동그라미, 안 읽은 구성원을 보여준다', (tester) async {
        final repository = FakeNoticeRepository(notices: [buildNotice(1)])
          ..readsByNoticeId[1] = NoticeReads(
            readCount: 2,
            totalCount: 4,
            readMembers: [reader(3), reader(5)],
            unreadMembers: const [
              NoticeReadMember(memberId: 7, userName: '박지훈'),
              NoticeReadMember(memberId: 8, userName: '최민아'),
            ],
          );
        await pumpPage(tester, repository, page);
        await tester.pumpAndSettle();

        expect(find.text('읽은 구성원'), findsOneWidget);
        expect(find.text('2/4'), findsOneWidget);
        expect(avatarsInReads(), findsNWidgets(2));
        expect(find.text('박지훈, 최민아 님이 아직 안 읽었어요.'), findsOneWidget);
      });

      testWidgets('읽은 구성원이 7명이면 동그라미 6개와 +1 을 보여준다', (tester) async {
        final repository = FakeNoticeRepository(notices: [buildNotice(1)])
          ..readsByNoticeId[1] = NoticeReads(
            readCount: 7,
            totalCount: 7,
            readMembers: [for (var id = 1; id <= 7; id++) reader(id)],
            unreadMembers: const [],
          );
        await pumpPage(tester, repository, page);
        await tester.pumpAndSettle();

        expect(avatarsInReads(), findsNWidgets(6));
        expect(find.text('+1'), findsOneWidget);
        expect(find.text('모두 읽었어요.'), findsOneWidget);
      });

      testWidgets('읽음 현황을 불러오지 못해도 공지 내용은 그대로 보여준다', (tester) async {
        final repository = FakeNoticeRepository(
          notices: [buildNotice(1, title: '10월 회비 안내')],
        )..readsError = Exception('시간 초과');
        await pumpPage(tester, repository, page);
        await tester.pumpAndSettle();

        expect(find.text('10월 회비 안내'), findsOneWidget);
        expect(find.text('읽음 현황을 불러오지 못했어요.'), findsOneWidget);
      });

      testWidgets('읽음 현황을 불러오지 못한 뒤 다시 시도를 누르면 다시 불러와 보여준다', (tester) async {
        final repository = FakeNoticeRepository(notices: [buildNotice(1)])
          ..readsError = Exception('시간 초과');
        await pumpPage(tester, repository, page);
        await tester.pumpAndSettle();

        repository.readsError = null;
        await tester.tap(find.text('다시 시도'));
        await tester.pumpAndSettle();

        expect(find.text('읽음 현황을 불러오지 못했어요.'), findsNothing);
        expect(find.text('0/0'), findsOneWidget);
      });

      group('공지 목록의 읽은 수 갱신', () {
        const readsRequest = NoticeDetailRequest(meetingId: 1, noticeId: 22);
        const reads = NoticeReads(
          readCount: 1,
          totalCount: 2,
          readMembers: [NoticeReadMember(memberId: 3, userName: '김모아')],
          unreadMembers: [NoticeReadMember(memberId: 5, userName: '이모아')],
        );

        late FakeNoticeRepository repository;
        late ProviderContainer container;

        setUp(() {
          repository = FakeNoticeRepository(
            notices: [
              for (var id = 1; id <= 25; id++)
                buildNotice(id, readCount: 0, totalCount: 2),
            ],
          )..readsByNoticeId[22] = reads;
          container = ProviderContainer.test(
            overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
            retry: (_, _) => null,
          );
        });

        /// 같은 컨테이너 위에 [body] 를 띄웁니다. (화면을 바꿔 끼워도 Provider 상태는 유지)
        Future<void> pumpBody(WidgetTester tester, Widget body) {
          return tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(home: Scaffold(body: body)),
            ),
          );
        }

        /// 공지 목록 화면이 열려 있는 것처럼 구독하고 첫 페이지를 기다립니다.
        Future<void> openList() async {
          container.listen(noticeListProvider(1), (_, _) {});
          await container.read(noticeListProvider(1).future);
        }

        List<Notice> listedNotices() =>
            container.read(noticeListProvider(1)).requireValue.notices;

        testWidgets('읽음 현황을 받으면 목록에서 그 공지의 읽은 수만 바꾼다', (tester) async {
          // 첫 페이지에 있는 공지를 읽는 상황입니다. (22 는 둘째 페이지)
          repository.readsByNoticeId[3] = reads;
          await openList();

          await pumpBody(
            tester,
            const NoticeReadsView(
              request: NoticeDetailRequest(meetingId: 1, noticeId: 3),
            ),
          );
          await tester.pumpAndSettle();

          final notices = listedNotices();
          expect(notices.firstWhere((notice) => notice.id == 3).readCount, 1);
          expect(
            notices.where((notice) => notice.readCount == 0),
            hasLength(19),
          );
        });

        testWidgets('더 불러온 페이지의 공지를 읽어도 불러온 페이지를 유지한다', (tester) async {
          await openList();
          await container.read(noticeListProvider(1).notifier).loadMore();

          await pumpBody(tester, const NoticeReadsView(request: readsRequest));
          await tester.pumpAndSettle();

          expect(repository.getNoticesCallCount, 2);
          expect(listedNotices(), hasLength(25));
          expect(
            listedNotices().firstWhere((notice) => notice.id == 22).readCount,
            1,
          );
        });

        testWidgets('읽음 현황 응답 전에 화면을 닫으면 목록을 바꾸지 않는다', (tester) async {
          repository.readsGate = Completer<void>();
          await openList();
          await container.read(noticeListProvider(1).notifier).loadMore();
          await pumpBody(tester, const NoticeReadsView(request: readsRequest));
          await tester.pump();

          await pumpBody(tester, const SizedBox());
          await tester.pump();
          repository.readsGate!.complete();
          await tester.pumpAndSettle();

          expect(
            listedNotices().every((notice) => notice.readCount == 0),
            isTrue,
          );
        });

        testWidgets('공지 목록이 열려 있지 않으면 읽음 현황을 받아도 목록을 불러오지 않는다', (tester) async {
          await pumpBody(tester, const NoticeReadsView(request: readsRequest));
          await tester.pumpAndSettle();

          expect(repository.getNoticesCallCount, 0);
        });

        testWidgets('목록이 오류 상태면 늦게 온 읽음 현황이 오류를 지우지 않는다', (tester) async {
          repository.readsGate = Completer<void>();
          await openList();
          await container.read(noticeListProvider(1).notifier).loadMore();
          await pumpBody(tester, const NoticeReadsView(request: readsRequest));
          await tester.pump();

          // 읽음 현황 응답을 기다리는 사이에 목록 조회가 권한 오류로 실패합니다.
          repository.error = const ApiException(
            code: ApiErrorCode.forbidden,
            message: '모임 구성원이 아닙니다.',
          );
          container.invalidate(noticeListProvider(1));
          await tester.pump();
          await tester.pump();
          repository.error = null;
          repository.readsGate!.complete();
          await tester.pumpAndSettle();

          expect(container.read(noticeListProvider(1)).hasError, isTrue);
        });

        testWidgets('당겨서 새로고침하는 사이 보낸 읽음 현황의 이전 응답이 최신 읽은 수를 덮지 않는다', (
          tester,
        ) async {
          repository.readsByNoticeId[3] = reads; // 이 요청을 보낼 때의 읽은 수는 1
          await openList();
          // 당겨서 새로고침이 진행 중일 때 공지 상세에 들어가 읽음 현황을 요청합니다.
          repository.pageGates[0] = Completer<void>();
          repository.notices[2] = buildNotice(3, readCount: 2, totalCount: 2);
          final refresh = container
              .read(noticeListProvider(1).notifier)
              .refresh();
          await tester.pump();
          repository.readsGate = Completer<void>();
          await pumpBody(
            tester,
            const NoticeReadsView(
              request: NoticeDetailRequest(meetingId: 1, noticeId: 3),
            ),
          );
          await tester.pump();

          // 그사이 다른 구성원이 읽어 서버의 읽은 수가 2 가 되고, 새로고침이 끝납니다.
          repository.readsByNoticeId[3] = const NoticeReads(
            readCount: 2,
            totalCount: 2,
            readMembers: [
              NoticeReadMember(memberId: 3, userName: '김모아'),
              NoticeReadMember(memberId: 5, userName: '이모아'),
            ],
            unreadMembers: [],
          );
          repository.pageGates[0]!.complete();
          await refresh;
          await tester.pump();

          repository.readsGate!.complete();
          await tester.pumpAndSettle();

          expect(
            listedNotices().firstWhere((notice) => notice.id == 3).readCount,
            2,
          );
        });

        testWidgets('읽음 현황 응답을 기다리는 사이 목록을 새로 불러오면 이전 응답이 최신 읽은 수를 덮지 않는다', (
          tester,
        ) async {
          repository.readsGate = Completer<void>();
          repository.readsByNoticeId[3] = reads; // 이 요청을 보낼 때의 읽은 수는 1
          await openList();
          await pumpBody(
            tester,
            const NoticeReadsView(
              request: NoticeDetailRequest(meetingId: 1, noticeId: 3),
            ),
          );
          await tester.pump();

          // 다른 구성원이 읽어 서버의 읽은 수가 2 가 된 뒤 목록을 새로 불러옵니다.
          const latestReads = NoticeReads(
            readCount: 2,
            totalCount: 2,
            readMembers: [
              NoticeReadMember(memberId: 3, userName: '김모아'),
              NoticeReadMember(memberId: 5, userName: '이모아'),
            ],
            unreadMembers: [],
          );
          repository.readsByNoticeId[3] = latestReads;
          repository.notices[2] = buildNotice(3, readCount: 2, totalCount: 2);
          container.invalidate(noticeListProvider(1));
          await container.read(noticeListProvider(1).future);
          await tester.pump();

          repository.readsGate!.complete();
          await tester.pumpAndSettle();

          expect(
            listedNotices().firstWhere((notice) => notice.id == 3).readCount,
            2,
          );
        });
      });
    });

    testWidgets('수정 후 상세를 다시 불러오는 동안에도 이전 내용을 그대로 보여준다', (tester) async {
      final repository = FakeNoticeRepository(
        notices: [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')],
      );
      await pumpPage(tester, repository, page, myRole: FakeGroupMyRole.admin());
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(NoticeDetailPage)),
      );

      repository.detailGate = Completer<void>();
      container.invalidate(
        noticeDetailProvider(
          const NoticeDetailRequest(meetingId: 1, noticeId: 1),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('10월 회비 안내'), findsOneWidget);

      repository.detailGate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('삭제에 성공했을 때 닫을 화면이 없으면 목록으로 이동한다', (tester) async {
      final repository = FakeNoticeRepository(notices: [buildNotice(1)]);
      final router = GoRouter(
        initialLocation: '/meetings/1/notices/1',
        routes: [
          GoRoute(
            path: '/meetings/:meetingId/notices',
            builder: (_, _) => const Scaffold(body: Text('목록 화면')),
          ),
          GoRoute(
            path: '/meetings/:meetingId/notices/:noticeId',
            builder: (_, _) => page,
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            noticeRepositoryProvider.overrideWithValue(repository),
            FakeGroupMyRole.admin().override,
          ],
          retry: (_, _) => null,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('공지 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();

      expect(find.byType(NoticeDetailPage), findsNothing);
      expect(find.text('목록 화면'), findsOneWidget);
      expect(repository.notices, isEmpty);
    });

    /// 삭제 확인까지 눌러 삭제 요청이 끝나지 않고 진행 중인 상태를 만듭니다.
    Future<FakeNoticeRepository> startDeleting(WidgetTester tester) async {
      final repository = FakeNoticeRepository(notices: [buildNotice(1)])
        ..deleteGate = Completer<void>();
      await pumpPage(tester, repository, page, myRole: FakeGroupMyRole.admin());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('공지 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pump();
      return repository;
    }

    /// 진행 중이던 삭제 요청을 실패로 끝냅니다.
    Future<void> failDeleting(
      WidgetTester tester,
      FakeNoticeRepository repository,
    ) async {
      repository.error = const ApiException(
        code: ApiErrorCode.unknown,
        message: '삭제에 실패했어요.',
      );
      repository.deleteGate!.complete();
      await tester.pumpAndSettle();
    }

    testWidgets('삭제하는 동안에는 수정·삭제 버튼을 누를 수 없다', (tester) async {
      final repository = await startDeleting(tester);

      final edit = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.edit_outlined),
      );
      final delete = tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip('공지 삭제'),
          matching: find.byType(IconButton),
        ),
      );
      expect(edit.onPressed, isNull);
      expect(delete.onPressed, isNull);

      await failDeleting(tester, repository);
    });

    testWidgets('삭제하는 동안에는 삭제 버튼 자리에 진행 표시를 보여준다', (tester) async {
      final repository = await startDeleting(tester);

      expect(
        find.descendant(
          of: find.byTooltip('공지 삭제'),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );

      await failDeleting(tester, repository);
    });

    testWidgets('삭제하는 동안에는 상단 뒤로 버튼을 누를 수 없다', (tester) async {
      final repository = await startDeleting(tester);

      final back = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.chevron_left),
      );
      expect(back.onPressed, isNull);

      await failDeleting(tester, repository);
    });

    testWidgets('삭제하는 동안에는 기기의 뒤로 가기를 눌러도 화면이 남는다', (tester) async {
      final repository = FakeNoticeRepository(notices: [buildNotice(1)])
        ..deleteGate = Completer<void>();
      await pumpPushedPage(
        tester,
        repository,
        page,
        myRole: FakeGroupMyRole.admin(),
      );
      await tester.tap(find.byTooltip('공지 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      // 삭제 확인창이 완전히 닫힌 뒤에 눌러야 뒤로 가기가 화면에 적용됩니다.
      await pumpFrames(tester);

      await tester.binding.handlePopRoute();
      await pumpFrames(tester);

      expect(find.byType(NoticeDetailPage), findsOneWidget);

      await failDeleting(tester, repository);
    });

    testWidgets('삭제에 실패하면 오류 안내를 보여준다', (tester) async {
      final repository = await startDeleting(tester);

      await failDeleting(tester, repository);

      expect(find.text('삭제에 실패했어요.'), findsOneWidget);
    });

    testWidgets('삭제에 실패하면 수정·삭제 버튼을 다시 누를 수 있다', (tester) async {
      final repository = await startDeleting(tester);

      await failDeleting(tester, repository);

      final edit = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.edit_outlined),
      );
      expect(edit.onPressed, isNotNull);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    /// 이전 화면 위에 상세를 띄우고 삭제를 끝까지 진행합니다.
    Future<FakeNoticeRepository> deleteSuccessfully(WidgetTester tester) async {
      final repository = FakeNoticeRepository(notices: [buildNotice(1)]);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: Text('이전 화면')),
          ),
          GoRoute(path: '/detail', builder: (_, _) => page),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            noticeRepositoryProvider.overrideWithValue(repository),
            FakeGroupMyRole.admin().override,
          ],
          retry: (_, _) => null,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      unawaited(router.push('/detail'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('공지 삭제'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('삭제'));
      await tester.pumpAndSettle();
      return repository;
    }

    testWidgets('삭제에 성공하면 상세 화면을 닫고 이전 화면으로 돌아간다', (tester) async {
      final repository = await deleteSuccessfully(tester);

      expect(find.byType(NoticeDetailPage), findsNothing);
      expect(find.text('이전 화면'), findsOneWidget);
      expect(repository.notices, isEmpty);
    });

    testWidgets('삭제에 성공하면 공지를 삭제했다는 안내를 보여준다', (tester) async {
      await deleteSuccessfully(tester);

      expect(find.text('공지를 삭제했어요.'), findsOneWidget);
    });

    testWidgets('작년 공지도 작성일에 연도를 함께 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(
          notices: [
            Notice(
              id: 1,
              title: '작년 공지',
              content: '내용',
              createdAt: DateTime(DateTime.now().year - 1, 9, 12),
            ),
          ],
        ),
        page,
      );
      await tester.pumpAndSettle();

      expect(find.text('${DateTime.now().year - 1}년 9월 12일'), findsOneWidget);
    });

    // 예외처리 4-6
    testWidgets('삭제되었거나 없는 공지는 안내하고 목록으로 가는 버튼을 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(),
        const NoticeDetailPage(meetingId: 1, noticeId: 999),
      );
      await tester.pumpAndSettle();

      expect(find.text('삭제되었거나 존재하지 않는 공지입니다.'), findsOneWidget);
      expect(find.text('목록으로'), findsOneWidget);
    });
  });

  group('내 역할 조회 대상 모임', () {
    testWidgets('상세 화면은 공지 ID가 아니라 모임 ID로 내 역할을 조회한다', (tester) async {
      final myRole = FakeGroupMyRole.admin();

      await pumpPage(
        tester,
        FakeNoticeRepository(notices: [buildNotice(9)]),
        const NoticeDetailPage(meetingId: 5, noticeId: 9),
        myRole: myRole,
      );
      await tester.pumpAndSettle();

      expect(myRole.requestedGroupIds, [5]);
    });

    testWidgets('목록 화면은 화면의 모임 ID로 내 역할을 조회한다', (tester) async {
      final myRole = FakeGroupMyRole.admin();

      await pumpPage(
        tester,
        FakeNoticeRepository(),
        const NoticeListPage(meetingId: 5),
        myRole: myRole,
      );
      await tester.pumpAndSettle();

      expect(myRole.requestedGroupIds, [5]);
    });
  });

  group('내 역할 조회 실패', () {
    const roleError = GroupFailure(GroupFailureReason.unavailable);

    testWidgets('역할 조회에 실패하면 공지가 있어도 작성 버튼 대신 다시 시도 버튼을 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(notices: [buildNotice(1)]),
        const NoticeListPage(meetingId: 1),
        myRole: FakeGroupMyRole.admin()..error = roleError,
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('권한 확인 다시 시도'), findsOneWidget);
      expect(find.byTooltip('공지 작성'), findsNothing);
    });

    testWidgets('다시 시도해 역할 조회에 성공하면 작성 버튼이 나타난다', (tester) async {
      final myRole = FakeGroupMyRole.admin()..error = roleError;
      await pumpPage(
        tester,
        FakeNoticeRepository(notices: [buildNotice(1)]),
        const NoticeListPage(meetingId: 1),
        myRole: myRole,
      );
      await tester.pumpAndSettle();

      myRole.error = null;
      await tester.tap(find.byTooltip('권한 확인 다시 시도'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('권한 확인 다시 시도'), findsNothing);
      expect(find.byTooltip('공지 작성'), findsOneWidget);
    });

    testWidgets('공지가 없을 때도 관리자 확인을 다시 시도할 수 있다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(),
        const NoticeListPage(meetingId: 1),
        myRole: FakeGroupMyRole.admin()..error = roleError,
      );
      await tester.pumpAndSettle();

      expect(find.text('아직 등록된 공지가 없어요'), findsOneWidget);
      expect(find.text('권한 다시 확인'), findsOneWidget);
      expect(find.text('공지 작성하기'), findsNothing);
    });

    testWidgets('상세 화면에서도 다시 시도 버튼을 보여준다', (tester) async {
      await pumpPage(
        tester,
        FakeNoticeRepository(notices: [buildNotice(1)]),
        const NoticeDetailPage(meetingId: 1, noticeId: 1),
        myRole: FakeGroupMyRole.admin()..error = roleError,
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('권한 확인 다시 시도'), findsOneWidget);
      expect(find.byTooltip('공지 삭제'), findsNothing);
    });
  });

  group('작성·수정 화면 진입 권한', () {
    Future<void> openByUrl(
      WidgetTester tester,
      FakeNoticeRepository repository,
      String location, {
      FakeGroupMyRole? myRole,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            noticeRepositoryProvider.overrideWithValue(repository),
            (myRole ?? FakeGroupMyRole()).override,
          ],
          retry: (_, _) => null,
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: location,
              routes: noticeRoutes,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final notices = [buildNotice(1, title: '10월 회비 안내', content: '10일까지 납부')];

    testWidgets('일반 구성원이 주소로 작성 화면에 들어오면 목록으로 보낸다', (tester) async {
      await openByUrl(
        tester,
        FakeNoticeRepository(notices: notices),
        '/meetings/1/notices/new',
      );

      expect(find.text('공지 작성'), findsNothing);
      expect(find.text('10월 회비 안내'), findsOneWidget);
    });

    testWidgets('일반 구성원이 주소로 수정 화면에 들어오면 목록으로 보낸다', (tester) async {
      await openByUrl(
        tester,
        FakeNoticeRepository(notices: notices),
        '/meetings/1/notices/1/edit',
      );

      expect(find.text('공지 수정'), findsNothing);
      expect(find.text('10월 회비 안내'), findsOneWidget);
    });

    testWidgets('관리자는 작성·수정 화면에 들어갈 수 있다', (tester) async {
      final repository = FakeNoticeRepository(notices: notices);
      final myRole = FakeGroupMyRole.admin();

      await openByUrl(
        tester,
        repository,
        '/meetings/1/notices/new',
        myRole: myRole,
      );
      expect(find.text('공지 작성'), findsOneWidget);

      await openByUrl(
        tester,
        repository,
        '/meetings/1/notices/1/edit',
        myRole: myRole,
      );
      expect(find.text('공지 수정'), findsOneWidget);
    });

    testWidgets('관리자 여부를 확인하지 못하면 작성 화면에 들여보내지 않는다', (tester) async {
      await openByUrl(
        tester,
        FakeNoticeRepository(notices: notices),
        '/meetings/1/notices/new',
        myRole: FakeGroupMyRole.admin()
          ..error = const GroupFailure(GroupFailureReason.unavailable),
      );

      expect(find.text('공지 작성'), findsNothing);
    });

    testWidgets('주소의 모임 ID로 관리자 여부를 확인한다', (tester) async {
      final myRole = FakeGroupMyRole.admin();

      await openByUrl(
        tester,
        FakeNoticeRepository(notices: [buildNotice(9)]),
        '/meetings/5/notices/9/edit',
        myRole: myRole,
      );

      expect(myRole.requestedGroupIds, isNotEmpty);
      expect(myRole.requestedGroupIds, everyElement(5));
    });
  });
}
