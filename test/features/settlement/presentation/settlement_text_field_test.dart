import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/app/theme/app_theme.dart';
import 'package:moamoa/features/settlement/presentation/widgets/settlement_text_field.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final loader = FontLoader('Pretendard')
      ..addFont(rootBundle.load('assets/fonts/PretendardVariable.ttf'));
    await loader.load();
  });
  group(SettlementTextField, () {
    testWidgets('Figma처럼 라벨4px·간격8px·입력높이54px로 표시한다', (tester) async {
      final controller = TextEditingController(text: '120,000원');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 353,
                child: SettlementTextField(
                  controller: controller,
                  label: '총 금액',
                  outlined: true,
                ),
              ),
            ),
          ),
        ),
      );
      final label = tester.getRect(find.text('총 금액'));
      final field = tester.getRect(find.byType(TextFormField));
      expect(label.left - field.left, 4);
      expect(field.top - label.bottom, closeTo(8, 0.1));
      expect(field.height, closeTo(54, 0.1));
      expect(tester.getTopLeft(find.byType(EditableText)).dx - field.left, 20);
      expect(tester.takeException(), isNull);
    });
    for (final outlined in [false, true]) {
      testWidgets('강조 여부가 $outlined 이면 포커스 시 기본 상태보다 굵은 테두리를 표시한다', (
        tester,
      ) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: SettlementTextField(
                controller: controller,
                label: '총 금액',
                outlined: outlined,
              ),
            ),
          ),
        );
        InputDecorator field() =>
            tester.widget<InputDecorator>(find.byType(InputDecorator));
        expect(field().isFocused, isFalse);
        final normal = field().decoration.enabledBorder!;
        expect(normal.borderSide.width, outlined ? 2 : 0);
        await tester.tap(find.byType(TextFormField));
        await tester.pumpAndSettle();
        expect(field().isFocused, isTrue);
        expect(
          field().decoration.focusedBorder!.borderSide.width,
          outlined ? 2.5 : 2,
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        expect(field().isFocused, isFalse);
        expect(field().decoration.enabledBorder, same(normal));
      });
    }

    testWidgets('320px 화면에서 글자를 두 배로 키워도 라벨과 입력이 겹치지 않는다', (tester) async {
      final controller = TextEditingController(text: '120,000원');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 280,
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
      );
      final label = tester.getRect(find.text('총 금액'));
      final field = tester.getRect(find.byType(TextFormField));
      expect(label.height, greaterThan(20));
      expect(field.top - label.bottom, closeTo(8, 0.1));
      expect(field.height, greaterThan(54));
      expect(tester.takeException(), isNull);
    });
    testWidgets('입력한 값을 임의 변환하지 않고 컨트롤러와 콜백에 전달한다', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? changed;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SettlementTextField(
              controller: controller,
              label: '총 금액',
              numeric: true,
              onChanged: (value) => changed = value,
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField), '1.5');
      expect(controller.text, '1.5');
      expect(changed, '1.5');
    });
    testWidgets('호출자가 제공한 검증 오류를 표시한다', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final form = GlobalKey<FormState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Form(
              key: form,
              child: SettlementTextField(
                controller: controller,
                label: '총 금액',
                validator: (value) => value.isEmpty ? '금액을 입력해 주세요.' : null,
              ),
            ),
          ),
        ),
      );
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('금액을 입력해 주세요.'), findsOneWidget);
      final field = tester.widget<InputDecorator>(find.byType(InputDecorator));
      final decoration = field.decoration;
      expect(decoration.errorBorder?.borderSide.width, 1.5);
      expect(decoration.errorBorder?.borderSide.color, const Color(0xFFE30000));
      expect(decoration.errorStyle?.color, const Color(0xFFE30000));
      expect(decoration.focusedErrorBorder, same(decoration.errorBorder));
      expect(tester.takeException(), isNull);
    });
    testWidgets('비활성 필드를 눌러도 입력을 시작하지 않는다', (tester) async {
      final controller = TextEditingController(text: '1000');
      addTearDown(controller.dispose);
      var changes = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SettlementTextField(
              controller: controller,
              label: '총 금액',
              outlined: true,
              enabled: false,
              onChanged: (_) => changes++,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(TextFormField));
      await tester.pump();
      final field = tester.widget<InputDecorator>(find.byType(InputDecorator));
      expect(field.isFocused, isFalse);
      expect(field.decoration.disabledBorder?.borderSide.width, 1);
      expect(tester.testTextInput.hasAnyClients, isFalse);
      expect(changes, 0);
      expect(controller.text, '1000');
    });
  });
}
