import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_9/main.dart';

void main() {
  testWidgets('Все четыре кнопки обновляют результат через Cubit', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '10');
    await tester.enterText(fields.at(1), '5');

    for (final example in {'+': '15', '−': '5', '×': '50', '÷': '2'}.entries) {
      await tester.tap(find.widgetWithText(ElevatedButton, example.key));
      await tester.pump();
      final result = tester.widget<Text>(find.byKey(const ValueKey('result')));
      expect(result.data, example.value);
    }
  });

  testWidgets('Ошибки отображаются, после исправления можно считать', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.widgetWithText(ElevatedButton, '+'));
    await tester.pump();
    expect(find.text('Заполните оба поля.'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'abc');
    await tester.enterText(fields.at(1), '0');
    await tester.tap(find.widgetWithText(ElevatedButton, '+'));
    await tester.pump();
    expect(find.text('Введите корректные числа.'), findsOneWidget);

    await tester.enterText(fields.at(0), '10');
    await tester.tap(find.widgetWithText(ElevatedButton, '÷'));
    await tester.pump();
    expect(find.text('На ноль делить нельзя.'), findsOneWidget);

    await tester.enterText(fields.at(1), '2,5');
    await tester.tap(find.widgetWithText(ElevatedButton, '÷'));
    await tester.pump();
    expect(find.text('4'), findsOneWidget);
    expect(find.text('На ноль делить нельзя.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Узкий экран и открытая клавиатура не вызывают переполнение', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byType(TextField).first, '-2,5');
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
