import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/app/theme/app_theme.dart';
import 'package:moamoa/features/group/presentation/pages/group_form_page.dart';
import 'package:moamoa/features/group/presentation/providers/group_providers.dart';

import '../test/features/group/fake_group_repository.dart';

const outputDirectory = String.fromEnvironment(
  'GROUP_CAPTURE_DIR',
  defaultValue: 'build/group_join_method_screenshots',
);

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Pretendard',
    )..addFont(rootBundle.load('assets/fonts/PretendardVariable.ttf'))).load();
  });
  group(GroupFormPage, () {
    for (final width in [393, 320]) {
      testWidgets('$width px 모임 소개 화면을 캡처한다', (tester) async {
        tester.view.physicalSize = Size(width.toDouble(), 852);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: ProviderScope(
              overrides: [
                groupRepositoryProvider.overrideWithValue(
                  FakeGroupRepository(),
                ),
                groupCurrentUserNameProvider.overrideWithValue('성은'),
              ],
              child: MaterialApp(
                theme: AppTheme.light,
                debugShowCheckedModeBanner: false,
                home: const GroupFormPage(isJoining: false),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), '스터디 모아');
        await tester.pump();
        await tester.tap(find.text('다음'));
        await tester.pumpAndSettle();
        expect(find.text('승인 후 가입'), findsNothing);
        expect(tester.takeException(), isNull);
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final captured = await boundary.toImage(pixelRatio: 1);
          final bytes = await captured.toByteData(
            format: ui.ImageByteFormat.png,
          );
          final file = File('$outputDirectory/join-method-$width.png');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
          captured.dispose();
        });
      });
    }
  });
}
