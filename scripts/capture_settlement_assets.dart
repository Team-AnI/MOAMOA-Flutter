import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/app/theme/app_theme.dart';

const _outputDirectory = String.fromEnvironment(
  'SETTLEMENT_ASSETS_DIR',
  defaultValue: 'build/settlement_assets',
);
const _assets = [
  (label: '연결 일정', name: 'settlement_calendar_check', size: 20.0),
  (label: '연결 일정 잠금', name: 'settlement_lock', size: 18.0),
  (label: '정산 대상', name: 'settlement_users_three', size: 18.0),
  (label: '납부 기한', name: 'settlement_calendar_blank', size: 18.0),
  (label: '입금 계좌', name: 'settlement_bank', size: 20.0),
  (label: '닫기 · 재사용', name: 'close', size: 20.0),
  (label: '뒤로가기 · 재사용', name: 'back', size: 20.0),
  (label: '상세 진입 · 재사용', name: 'chevron', size: 16.0),
];

void main() {
  group('정산 SVG 리소스 렌더링', () {
    setUpAll(() async {
      await (FontLoader('Pretendard')
            ..addFont(rootBundle.load('assets/fonts/PretendardVariable.ttf')))
          .load();
    });
    testWidgets('원본 크기와 확대된 아이콘 카탈로그를 저장한다', (tester) async {
      tester.view.physicalSize = const Size(680, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: key,
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('정산 SVG 리소스', style: TextStyle(fontSize: 24)),
                    const SizedBox(height: 8),
                    const Text('Figma 원본 크기 / 3배 확대 · 제품 화면과 별도'),
                    const SizedBox(height: 16),
                    for (final asset in _assets)
                      SizedBox(
                        height: 78,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 290,
                              child: Text(
                                '${asset.label} · ${asset.size.toInt()}px\n${asset.name}.svg',
                              ),
                            ),
                            SizedBox(
                              width: 80,
                              child: Center(
                                child: SvgPicture.asset(
                                  'assets/group/${asset.name}.svg',
                                  width: asset.size,
                                  height: asset.size,
                                ),
                              ),
                            ),
                            const SizedBox(width: 32),
                            Transform.scale(
                              scale: 3,
                              child: SvgPicture.asset(
                                'assets/group/${asset.name}.svg',
                                width: asset.size,
                                height: asset.size,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        if (bytes == null) {
          throw StateError('정산 SVG 카탈로그를 PNG로 변환하지 못했습니다.');
        }
        final file = File('$_outputDirectory/catalog.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(bytes.buffer.asUint8List());
        image.dispose();
      });
    });
  });
}
