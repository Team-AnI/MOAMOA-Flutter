import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/group/domain/entities/current_group.dart';
import 'package:moamoa/features/group/domain/entities/group.dart';
import 'package:moamoa/features/group/domain/entities/group_member.dart';
import 'package:moamoa/features/group/domain/entities/member_role.dart';
import 'package:moamoa/features/group/presentation/pages/group_list_manage_page.dart';
import 'package:moamoa/features/group/presentation/pages/group_list_page.dart';
import 'package:moamoa/features/group/presentation/providers/group_list_preferences_provider.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';
import 'package:moamoa/features/group/presentation/widgets/group_list_menu.dart';
import 'package:moamoa/features/group/presentation/widgets/group_list_section.dart';

import '../fake_group_repository.dart';

CurrentGroup makeDesignGroup(int id, String name, MemberRole role) =>
    CurrentGroup(
      group: Group(id: id, name: name, memberCount: id + 2),
      membership: GroupMember(groupId: id, role: role),
    );

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Pretendard',
    )..addFont(rootBundle.load('assets/fonts/PretendardVariable.ttf'))).load();
  });
  final groups = [
    makeDesignGroup(1, '스터디 모아', MemberRole.admin),
    makeDesignGroup(2, '독서 클럽', MemberRole.admin),
    makeDesignGroup(3, '주말 등산 모임', MemberRole.member),
    makeDesignGroup(4, '사이드 프로젝트 팀', MemberRole.member),
  ];
  ProviderContainer container({List<CurrentGroup>? entries}) {
    final repo = FakeGroupRepository()..groups = entries ?? groups;
    final value = ProviderContainer(
      overrides: [
        groupRepositoryProvider.overrideWithValue(repo),
        groupCurrentUserNameProvider.overrideWithValue('성은'),
      ],
    );
    addTearDown(value.dispose);
    return value;
  }

  Future<void> open(
    WidgetTester tester,
    ProviderContainer value, {
    Widget? page,
    GlobalKey? boundary,
  }) async {
    await value.read(groupProvider.notifier).loadGroups();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: value,
        child: RepaintBoundary(
          key: boundary,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            home: page ?? const GroupListPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('목록 카드 역할 표시', () {
    for (final role in {
      MemberRole.admin: '관리자',
      MemberRole.member: '구성원',
      MemberRole.unknown: '알 수 없는 역할',
    }.entries) {
      for (final count in <({num? value, String description, String? label})>[
        (value: null, description: '없는', label: null),
        (value: -1, description: '음수인', label: null),
        (value: 1.5, description: '소수인', label: null),
        (value: 0, description: '0명인', label: '구성원 0명'),
        (value: 8, description: '8명인', label: '구성원 8명'),
      ]) {
        testWidgets(
          '${role.value}의 인원 수가 ${count.description} 경우 카드와 메뉴 문구를 표시한다',
          (tester) async {
            final current = makeDesignGroup(1, '표시 검증 모임', role.key);
            final value = container(
              entries: [
                current.copyWith(
                  group: current.group.copyWith(memberCount: count.value),
                ),
              ],
            );
            await open(tester, value);
            expect(
              find.descendant(
                of: find.byType(GroupListSection),
                matching: find.text(count.label ?? role.value),
              ),
              findsOneWidget,
            );
            await tester.tap(find.byTooltip('표시 검증 모임 메뉴'));
            await tester.pumpAndSettle();
            expect(
              find.descendant(
                of: find.byType(GroupListMenu),
                matching: find.text(
                  count.label == null
                      ? role.value
                      : '${role.value} · ${count.label}',
                ),
              ),
              findsOneWidget,
            );
            expect(
              value.read(groupProvider).groups.single.membership.role,
              role.key,
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });

  group('내 모임 목록 표시 설정', () {
    testWidgets('더보기에서 고정하면 같은 역할의 목록 맨 위로 이동한다', (tester) async {
      final value = container();
      await open(tester, value);
      await tester.tap(find.byTooltip('독서 클럽 메뉴'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('맨 위에 고정'));
      await tester.pumpAndSettle();
      final section = tester
          .widgetList<GroupListSection>(find.byType(GroupListSection))
          .first;
      expect(section.groups.map((current) => current.group.id), [2, 1]);
      expect(value.read(groupProvider).groups, groups);
    });

    testWidgets('보관한 마지막 모임도 관리 화면에서 다시 표시할 수 있다', (tester) async {
      final value = container();
      await open(tester, value);
      for (final current in groups) {
        value
            .read(groupListPreferencesProvider.notifier)
            .toggleArchive(current.group.id);
      }
      await tester.pumpAndSettle();
      expect(find.byType(GroupListSection), findsNothing);
      expect(find.text('표시할 모임이 없어요.'), findsOneWidget);
      expect(find.text('보관한 모임은 아래 모임 관리에서 다시 표시할 수 있어요.'), findsOneWidget);
      await tester.tap(find.text('모임 관리 · 보관한 모임 4'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('보관한 모임'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('복원').first);
      await tester.pumpAndSettle();
      expect(value.read(groupListPreferencesProvider).archivedIds, [2, 3, 4]);
      expect(value.read(groupProvider).groups.length, 4);
      await tester.tap(find.byTooltip('뒤로'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('완료'));
      await tester.pumpAndSettle();
      expect(find.text('표시할 모임이 없어요.'), findsNothing);
      expect(find.byType(GroupListSection), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('역할별 드래그 정렬 후 새로고침해도 순서와 고정이 유지된다', (tester) async {
      final value = container();
      await open(tester, value, page: const GroupListManagePage());
      final handles = find.descendant(
        of: find.byType(ReorderableListView).first,
        matching: find.byType(ReorderableDragStartListener),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(handles.first),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await gesture.moveTo(
        tester.getCenter(handles.last) + const Offset(0, 80),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.up();
      await tester.pumpAndSettle();
      value.read(groupListPreferencesProvider.notifier).togglePin(3);
      await value.read(groupProvider.notifier).loadGroups();
      await tester.pumpAndSettle();
      expect(value.read(groupListPreferencesProvider).orderedIds, [2, 1]);
      expect(value.read(groupListPreferencesProvider).pinnedIds, [3]);
      expect(
        tester.getTopLeft(find.text('독서 클럽')).dy,
        lessThan(tester.getTopLeft(find.text('스터디 모아')).dy),
      );
    });

    testWidgets('세 모임을 맨 아래·맨 위로 드래그하고 같은 위치에 놓아도 정상이다', (tester) async {
      final value = container(
        entries: [
          ...groups,
          makeDesignGroup(5, '세 번째 관리자 모임', MemberRole.admin),
        ],
      );
      await open(tester, value, page: const GroupListManagePage());
      final handles = find.descendant(
        of: find.byType(ReorderableListView).first,
        matching: find.byType(ReorderableDragStartListener),
      );
      Future<void> drag(Finder handle, double distance) async {
        final gesture = await tester.startGesture(tester.getCenter(handle));
        await tester.pump(const Duration(milliseconds: 500));
        await gesture.moveBy(Offset(0, distance));
        await tester.pump(const Duration(milliseconds: 600));
        await gesture.up();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      final separation =
          tester.getCenter(handles.last).dy -
          tester.getCenter(handles.first).dy;
      await drag(handles.first, separation + 100);
      expect(value.read(groupListPreferencesProvider).orderedIds, [2, 5, 1]);
      await drag(handles.last, -separation - 100);
      expect(value.read(groupListPreferencesProvider).orderedIds, [1, 2, 5]);
      await drag(handles.first, 0);
      expect(value.read(groupListPreferencesProvider).orderedIds, [1, 2, 5]);
      expect(value.read(groupProvider).groups.map((entry) => entry.group.id), [
        1,
        2,
        3,
        4,
        5,
      ]);
    });

    for (final size in [const Size(393, 852), const Size(320, 568)]) {
      testWidgets('목록·메뉴·관리가 ${size.width} 폭에서 잘리지 않는다', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final value = container();
        final boundary = GlobalKey();
        await open(tester, value, boundary: boundary);
        await capture(tester, boundary, 'list-${size.width.toInt()}');
        await tester.tap(find.byTooltip('스터디 모아 메뉴'));
        await tester.pumpAndSettle();
        expect(find.text('관리자는 모임을 나갈 수 없어요'), findsOneWidget);
        await capture(tester, boundary, 'menu-${size.width.toInt()}');
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('맨 위에 고정'));
        await tester.pumpAndSettle();
        final manageBoundary = GlobalKey();
        await open(
          tester,
          value,
          page: const GroupListManagePage(),
          boundary: manageBoundary,
        );
        await capture(tester, manageBoundary, 'manage-${size.width.toInt()}');
        expect(tester.takeException(), isNull);
        for (final current in groups) {
          value
              .read(groupListPreferencesProvider.notifier)
              .toggleArchive(current.group.id);
        }
        final archivedBoundary = GlobalKey();
        await open(tester, value, boundary: archivedBoundary);
        expect(find.text('표시할 모임이 없어요.'), findsOneWidget);
        expect(find.text('모임 관리 · 보관한 모임 4'), findsOneWidget);
        await capture(
          tester,
          archivedBoundary,
          'all-archived-${size.width.toInt()}',
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}

Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
  const outputDirectory = String.fromEnvironment('GROUP_SCREENSHOTS');
  if (outputDirectory.isEmpty) return;
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final directory = Directory(outputDirectory);
    await directory.create(recursive: true);
    await File('${directory.path}/$name.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
  });
}
