import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/theme/moa_theme.dart';
import 'package:moamoa/core/widgets/moa_sheet_grabber.dart';

void main() {
  group(MoaSheetGrabber, () {
    testWidgets('시트 맨 위 손잡이를 36×5 크기와 grabber 색으로 그린다', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Column(children: [MoaSheetGrabber()])),
        ),
      );

      final handle = find.descendant(
        of: find.byType(MoaSheetGrabber),
        matching: find.byType(Container),
      );
      final decoration =
          tester.widget<Container>(handle).decoration! as BoxDecoration;

      expect(tester.getSize(find.byType(MoaSheetGrabber)).height, 20);
      expect(tester.getSize(handle), const Size(36, 5));
      expect(decoration.color, MoaColors.grabber);
    });
  });
}
