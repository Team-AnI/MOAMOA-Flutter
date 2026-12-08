import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/app/theme/app_theme.dart';

import '../test/features/settlement/presentation/settlement_list_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final width in [393.0, 320.0]) {
    for (final isAdmin in [false, true]) {
      final role = isAdmin ? 'admin' : 'member';
      testWidgets('$role 목록 ${width.toInt()}px 캡처', (tester) async {
        final loader = FontLoader('Pretendard')
          ..addFont(rootBundle.load('assets/fonts/PretendardVariable.ttf'));
        await loader.load();
        tester.view.physicalSize = Size(width, 788);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final boundary = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: RepaintBoundary(
              key: boundary,
              child: Scaffold(body: isAdmin ? adminList() : memberList()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final rendered = await render.toImage(pixelRatio: 1);
          try {
            final bytes = await rendered.toByteData(
              format: ui.ImageByteFormat.png,
            );
            if (bytes == null) throw StateError('PNG encoding failed');
            final directory = Directory('docs/screenshots/settlement-list')
              ..createSync(recursive: true);
            File('${directory.path}/flutter-$role-${width.toInt()}.png')
                .writeAsBytesSync(bytes.buffer.asUint8List());
          } finally {
            rendered.dispose();
          }
        });
      });
    }
  }
}
