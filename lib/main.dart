import 'package:flutter/material.dart';

import 'calculator_cubit.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Калькулятор',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8450C4)),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final _firstController = TextEditingController();
  final _secondController = TextEditingController();
  final _calculatorCubit = CalculatorCubit();

  String _result = '0';
  String _selectedOperation = '+';

  void _calculate(String operation) {
    _calculatorCubit.calculate(
      _firstController.text,
      _secondController.text,
      operation,
    );
    // Cubit хранит результат, setState обновляет его на экране.
    setState(() {
      _result = _calculatorCubit.state;
      _selectedOperation = operation;
    });
  }

  @override
  void dispose() {
    _calculatorCubit.close();
    _firstController.dispose();
    _secondController.dispose();
    super.dispose();
  }

  Widget _numberField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, color: Color(0xFF69647E)),
          ),
        ),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          textInputAction: controller == _firstController
              ? TextInputAction.next
              : TextInputAction.done,
          style: const TextStyle(fontSize: 20),
          decoration: InputDecoration(
            hintText: label,
            hintStyle: const TextStyle(fontSize: 16, color: Color(0xFF9B96AA)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF858096)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _operationButton(String operation, String label) {
    final selected = _selectedOperation == operation;

    return Expanded(
      child: SizedBox(
        height: 60,
        child: ElevatedButton(
          onPressed: () => _calculate(operation),
          style: ElevatedButton.styleFrom(
            elevation: 0,
            padding: EdgeInsets.zero,
            backgroundColor: selected
                ? const Color(0xFF8450C4)
                : const Color(0xFFEADFFF),
            foregroundColor: selected ? Colors.white : const Color(0xFF6B32AA),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Semantics(
            label: label,
            excludeSemantics: true,
            child: Text(operation, style: const TextStyle(fontSize: 32)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasError = double.tryParse(_result) == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Калькулятор',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFFE1D0F7),
        foregroundColor: const Color(0xFF180B2B),
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _numberField('Первое число', _firstController),
                    const SizedBox(height: 22),
                    _numberField('Второе число', _secondController),
                    const SizedBox(height: 34),
                    Row(
                      children: [
                        _operationButton('+', 'Сложение'),
                        const SizedBox(width: 10),
                        _operationButton('−', 'Вычитание'),
                        const SizedBox(width: 10),
                        _operationButton('×', 'Умножение'),
                        const SizedBox(width: 10),
                        _operationButton('÷', 'Деление'),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1E8FF),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Результат',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF69647E),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _result,
                              key: const ValueKey('result'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: hasError ? 18 : 48,
                                fontWeight: FontWeight.bold,
                                color: hasError
                                    ? Theme.of(context).colorScheme.error
                                    : const Color(0xFF4D1685),
                              ),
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
      ),
    );
  }
}
