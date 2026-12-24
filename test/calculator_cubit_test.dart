import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_9/calculator_cubit.dart';

void main() {
  late CalculatorCubit cubit;

  setUp(() {
    cubit = CalculatorCubit();
  });

  tearDown(() async {
    await cubit.close();
  });

  test('Начальный результат равен нулю', () {
    expect(cubit.state, '0');
  });

  test('Операции с отрицательными и дробными числами', () {
    cubit.calculate(' -2,5 ', '0.5', '+');
    expect(cubit.state, '-2');
    cubit.calculate('-2.5', '0,5', '−');
    expect(cubit.state, '-3');
    cubit.calculate('-2.5', '0.5', '×');
    expect(cubit.state, '-1.25');
    cubit.calculate('-2.5', '0.5', '÷');
    expect(cubit.state, '-5');
    cubit.calculate('0.1', '0.2', '+');
    expect(cubit.state, '0.3');
  });

  test('Пустые поля и некорректные числа', () {
    for (final pair in [
      ['', ''],
      [' ', '5'],
      ['10', ''],
    ]) {
      cubit.calculate(pair[0], pair[1], '+');
      expect(cubit.state, 'Заполните оба поля.');
    }
    for (final input in ['abc', '1,2,3', 'NaN', 'Infinity', '1e999']) {
      cubit.calculate(input, '5', '+');
      expect(cubit.state, 'Введите корректные числа.');
      cubit.calculate('5', input, '+');
      expect(cubit.state, 'Введите корректные числа.');
    }
  });

  test('Деление на ноль и переполнение обрабатываются без исключений', () {
    cubit.calculate('10', '-0', '÷');
    expect(cubit.state, 'На ноль делить нельзя.');
    cubit.calculate('1e308', '1e308', '×');
    expect(cubit.state, 'Результат слишком большой.');
    cubit.calculate('0', '5', '÷');
    expect(cubit.state, '0');
  });
}
