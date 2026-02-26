import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  State<CalculatorApp> createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  // Theme
  bool _isDark = false;

  // Calculator 
  String _display = "0";
  double? _firstOperand;
  String? _operator; 
  bool _shouldResetDisplay = false; 

  // Simple error message
  String? _errorMessage;

  // Feature 2
  void _allClear() {
    setState(() {
      _display = "0";
      _firstOperand = null;
      _operator = null;
      _shouldResetDisplay = false;
      _errorMessage = null;
    });
  }

  void _clearEntry() {
    setState(() {
      _display = "0";
      _errorMessage = null;
      _shouldResetDisplay = false;
    });
  }

  bool get _hasPendingState => _firstOperand != null || _operator != null || _display != "0";

  // Input
  void _onDigit(String digit) {
    setState(() {
      _errorMessage = null;

      if (_shouldResetDisplay || _display == "0") {
        _display = digit;
        _shouldResetDisplay = false;
      } else {
        _display += digit;
      }
    });
  }

  void _onOperator(String op) {
    setState(() {
      _errorMessage = null;

      final currentValue = double.tryParse(_display);

      if (currentValue == null) {
        _errorMessage = "Invalid number";
        _display = "Error";
        _firstOperand = null;
        _operator = null;
        _shouldResetDisplay = true;
        return;
      }

      // If no first operand yet you can store it
      if (_firstOperand == null) {
        _firstOperand = currentValue;
      } else if (_operator != null && !_shouldResetDisplay) {
        final result = _compute(_firstOperand!, currentValue, _operator!);
        if (result == null) return;
        _firstOperand = result;
        _display = _format(result);
      }

      _operator = op;
      _shouldResetDisplay = true;
    });
  }

  void _onEquals() {
    setState(() {
      _errorMessage = null;

      // Error if missing pieces for calculation
      if (_firstOperand == null || _operator == null) {
        _errorMessage = "Enter a full expression";
        return;
      }

      final secondOperand = double.tryParse(_display);
      if (secondOperand == null) {
        _errorMessage = "Invalid number";
        _display = "Error";
        _firstOperand = null;
        _operator = null;
        _shouldResetDisplay = true;
        return;
      }

      final result = _compute(_firstOperand!, secondOperand, _operator!);
      if (result == null) return; 

      _display = _format(result);

      // Reset  so the result becomes the new starting point
      _firstOperand = null;
      _operator = null;
      _shouldResetDisplay = true;
    });
  }

  double? _compute(double a, double b, String op) {
    if (op == "÷" && b == 0) {
      _errorMessage = "Cannot divide by 0";
      _display = "Error";
      _firstOperand = null;
      _operator = null;
      _shouldResetDisplay = true;
      return null;
    }

    switch (op) {
      case "+":
        return a + b;
      case "-":
        return a - b;
      case "×":
        return a * b;
      case "÷":
        return a / b;
      default:
        _errorMessage = "Unknown operator";
        _display = "Error";
        _firstOperand = null;
        _operator = null;
        _shouldResetDisplay = true;
        return null;
    }
  }

  String _format(double value) {
    if (value % 1 == 0) return value.toInt().toString();
    return value.toString();
  }

  // UI
  @override
  Widget build(BuildContext context) {
    final lightTheme = ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
    );

    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _isDark ? darkTheme : lightTheme,
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Calculator"),
          actions: [
            IconButton(
              tooltip: _isDark ? "Light Mode" : "Dark Mode",
              icon: Icon(_isDark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () {
                setState(() => _isDark = !_isDark);
              },
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              _buildDisplay(),
              if (_errorMessage != null) _buildErrorBar(),
              const SizedBox(height: 8),
              Expanded(child: _buildButtons()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDisplay() {
    return Container(
      padding: const EdgeInsets.all(16),
      alignment: Alignment.centerRight,
      child: Text(
        _display,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildErrorBar() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.errorContainer,
      ),
      child: Text(
        _errorMessage!,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onErrorContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildButtons() {
    final buttons = <_CalcButtonData>[
      // Row 1
      _CalcButtonData(text: _hasPendingState ? "AC" : "C", type: _BtnType.func),
      _CalcButtonData(text: "", type: _BtnType.empty), 
      _CalcButtonData(text: "", type: _BtnType.empty),
      _CalcButtonData(text: "÷", type: _BtnType.op),

      // Row 2
      _CalcButtonData(text: "7", type: _BtnType.num),
      _CalcButtonData(text: "8", type: _BtnType.num),
      _CalcButtonData(text: "9", type: _BtnType.num),
      _CalcButtonData(text: "×", type: _BtnType.op),

      // Row 3
      _CalcButtonData(text: "4", type: _BtnType.num),
      _CalcButtonData(text: "5", type: _BtnType.num),
      _CalcButtonData(text: "6", type: _BtnType.num),
      _CalcButtonData(text: "-", type: _BtnType.op),

      // Row 4
      _CalcButtonData(text: "1", type: _BtnType.num),
      _CalcButtonData(text: "2", type: _BtnType.num),
      _CalcButtonData(text: "3", type: _BtnType.num),
      _CalcButtonData(text: "+", type: _BtnType.op),

      // Row 5
      _CalcButtonData(text: "0", type: _BtnType.num, flex: 3),
      _CalcButtonData(text: "=", type: _BtnType.eq),
    ];

    return Padding(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final spacing = 10.0;
          final totalSpacing = spacing * 3; 
          final cellWidth = (constraints.maxWidth - totalSpacing) / 4;

          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: buttons.map((b) {
              final w = cellWidth * b.flex + spacing * (b.flex - 1);
              return SizedBox(
                width: w,
                height: cellWidth,
                child: _buildButton(b),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildButton(_CalcButtonData b) {
    if (b.type == _BtnType.empty) {
      return const SizedBox.shrink();
    }

    final isOperator = b.type == _BtnType.op;
    final isEqual = b.type == _BtnType.eq;
    final isFunc = b.type == _BtnType.func;

    final scheme = Theme.of(context).colorScheme;

    Color bg;
    Color fg;

    if (isEqual) {
      bg = scheme.primary;
      fg = scheme.onPrimary;
    } else if (isOperator) {
      bg = scheme.secondaryContainer;
      fg = scheme.onSecondaryContainer;
    } else if (isFunc) {
      bg = scheme.tertiaryContainer;
      fg = scheme.onTertiaryContainer;
    } else {
      bg = scheme.surfaceContainerHighest;
      fg = scheme.onSurface;
    }

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 1,
      ),
      onPressed: () {
        if (b.type == _BtnType.num) _onDigit(b.text);
        if (b.type == _BtnType.op) _onOperator(b.text);
        if (b.type == _BtnType.eq) _onEquals();
        if (b.type == _BtnType.func) {
          
          if (b.text == "AC") {
            _allClear();
          } else {
            _clearEntry();
          }
        }
      },
      child: Text(
        b.text,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
      ),
    );
  }
}

enum _BtnType { num, op, eq, func, empty }

class _CalcButtonData {
  final String text;
  final _BtnType type;
  final int flex;

  _CalcButtonData({
    required this.text,
    required this.type,
    this.flex = 1,
  });
}