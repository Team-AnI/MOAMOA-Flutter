import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/app/theme/app_theme.dart';
import 'package:moamoa/features/group/presentation/pages/group_home_page.dart';
import 'package:moamoa/features/group/presentation/widgets/group_tab_bar.dart';

const outputDirectory = String.fromEnvironment(
  'NAV_SCREENSHOT_DIR',
  defaultValue: 'build/navigation_screenshots',
);

void main() {
  group('Figma 하단 탭 실행화면 캡처', () {
    setUpAll(() async {
      await (FontLoader('Pretendard')
            ..addFont(rootBundle.load('assets/fonts/PretendardVariable.ttf')))
          .load();
    });
    for (final width in [393, 320]) {
      for (final home in [false, true]) {
        testWidgets('${home ? "모임 내부 5탭" : "최상위 3탭"} ${width}px', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width.toDouble(), home ? 852 : 64);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final key = GlobalKey();
          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                theme: AppTheme.light,
                debugShowCheckedModeBanner: false,
                home: RepaintBoundary(
                  key: key,
                  child: home
                      ? const GroupHomePage()
                      : const Scaffold(body: GroupTabBar()),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final snapshot = await boundary.toImage(pixelRatio: 1);
            // 실제 화면에서 하단 탭 64px만 캡처합니다.
            final recorder = ui.PictureRecorder();
            Canvas(recorder).drawImage(
              snapshot,
              Offset(0, 64 - snapshot.height.toDouble()),
              Paint(),
            );
            final picture = recorder.endRecording();
            final image = await picture.toImage(snapshot.width, 64);
            snapshot.dispose();
            picture.dispose();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File(
              '$outputDirectory/${home ? "group" : "app"}-$width.png',
            );
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
          await tester.pump();
        });
      }
    }
  });
}
