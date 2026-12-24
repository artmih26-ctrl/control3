import 'package:bloc/bloc.dart';

class CalculatorCubit extends Cubit<String> {
  CalculatorCubit() : super('0');

  void calculate(String firstText, String secondText, String operation) {
    if (firstText.trim().isEmpty || secondText.trim().isEmpty) {
      emit('Заполните оба поля.');
      return;
    }

    // Запятую заменяем точкой, чтобы поддержать оба способа записи дробей.
    final first = double.tryParse(firstText.trim().replaceAll(',', '.'));
    final second = double.tryParse(secondText.trim().replaceAll(',', '.'));

    if (first == null ||
        second == null ||
        !first.isFinite ||
        !second.isFinite) {
      emit('Введите корректные числа.');
      return;
    }

    double result;
    switch (operation) {
      case '+':
        result = first + second;
        break;
      case '−':
        result = first - second;
        break;
      case '×':
        result = first * second;
        break;
      case '÷':
        if (second == 0) {
          emit('На ноль делить нельзя.');
          return;
        }
        result = first / second;
        break;
      default:
        emit('Неизвестная операция.');
        return;
    }

    if (!result.isFinite) {
      emit('Результат слишком большой.');
      return;
    }

    // Убираем погрешность вида 0.30000000000000004 и лишнее .0.
    final rounded = double.parse(result.toStringAsPrecision(12));
    final text = rounded == 0 ? '0' : rounded.toString();
    emit(text.endsWith('.0') ? text.substring(0, text.length - 2) : text);
  }
}
