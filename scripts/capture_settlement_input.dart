import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/app/theme/app_theme.dart';
import 'package:moamoa/features/settlement/presentation/widgets/settlement_text_field.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('정산 입력 필드 캡처', () {
    testWidgets('Figma 기준 필드를 렌더링한다', (tester) async {
      final loader = FontLoader('Pretendard')
        ..addFont(rootBundle.load('assets/fonts/PretendardVariable.ttf'));
      await loader.load();
      tester.view.physicalSize = const Size(393, 300);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final controller = TextEditingController(text: '120,000원');
      addTearDown(controller.dispose);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 353,
                child: RepaintBoundary(
                  key: boundary,
                  child: ColoredBox(
                    color: Colors.white,
                    child: SettlementTextField(
                      controller: controller,
                      label: '총 금액',
                      outlined: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final render =
          boundary.currentContext!.findRenderObject() as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 1);
        try {
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          if (bytes == null) throw StateError('PNG encoding failed');
          final directory = Directory('docs/screenshots/settlement-input')
            ..createSync(recursive: true);
          File('${directory.path}/flutter.png')
              .writeAsBytesSync(bytes.buffer.asUint8List());
        } finally {
          image.dispose();
        }
      });
    });
  });
}
