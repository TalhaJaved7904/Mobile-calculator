import 'package:flutter/material.dart';
import 'package:flutter_application_4/widgets/custom_btn.dart';

class CalculatorUiScreen extends StatefulWidget {
  const CalculatorUiScreen({super.key});

  @override
  State<CalculatorUiScreen> createState() => _CalculatorUiScreenState();
}

class _CalculatorUiScreenState extends State<CalculatorUiScreen> {
  // What is shown on the screen.
  String displayValue = "0";

  // The calculator's memory.
  double? firstNum; // left side of the sum  (the "2" in 2 + 3)
  double? secondNum; // right side, remembered so pressing "=" again repeats it
  String? opr; // + - * /

  // Two flags that decide what the NEXT button press means.
  bool waitingForSecond = false; // an operator was just pressed -> next digit starts a new number
  bool justEvaluated = false; // "=" was just pressed -> next digit starts a brand new sum

  static const int maxDigits = 15; // stops the number from growing forever

  bool get _isError => displayValue == "Error";

  // ---------------------------------------------------------------- helpers

  /// "5." is what the display shows right after pressing ".", so strip the
  /// dot before parsing instead of trusting the parser to accept it.
  double _parse(String s) {
    final clean = s.endsWith(".") ? s.substring(0, s.length - 1) : s;
    return double.tryParse(clean) ?? 0;
  }

  /// Fixes floating point noise: 0.1 + 0.2 gives 0.30000000000000004
  /// in every programming language. Keeping 12 significant digits hides that.
  double _round(double v) => double.parse(v.toStringAsPrecision(12));

  /// Turns a double into display text without a useless ".0" (5.0 -> "5").
  String _format(double v) {
    if (v == 0) return "0"; // also turns -0.0 into "0"
    String s = v.toString();
    if (s.endsWith(".0")) s = s.substring(0, s.length - 2);
    return s;
  }

  /// Does the maths. Returns null when the answer is impossible (divide by 0).
  double? _calculate(double a, double b, String op) {
    double r;
    switch (op) {
      case "+":
        r = a + b;
        break;
      case "-":
        r = a - b;
        break;
      case "*":
        r = a * b;
        break;
      case "/":
        if (b == 0) return null;
        r = a / b;
        break;
      default:
        return b;
    }
    if (r.isNaN || r.isInfinite) return null;
    return _round(r);
  }

  void _reset() {
    displayValue = "0";
    firstNum = null;
    secondNum = null;
    opr = null;
    waitingForSecond = false;
    justEvaluated = false;
  }

  void _showError() {
    _reset();
    displayValue = "Error";
  }

  // ---------------------------------------------------------- button actions

  void _onClear() {
    setState(_reset);
  }

  void _onDigit(String digit) {
    setState(() {
      if (_isError || justEvaluated) _reset(); // start fresh after "=" or an error
      if (waitingForSecond) {
        displayValue = "0"; // operator was pressed, begin the second number
        waitingForSecond = false;
      }

      if (displayValue == "0") {
        displayValue = digit; // replace the lone zero instead of writing "07"
      } else if (displayValue == "-0") {
        displayValue = "-$digit";
      } else if (displayValue.replaceAll(RegExp(r'[^0-9]'), '').length < maxDigits) {
        displayValue += digit;
      }
    });
  }

  void _onDecimal() {
    setState(() {
      if (_isError || justEvaluated) _reset();
      if (waitingForSecond) {
        displayValue = "0"; // "5 + ." should become "0."
        waitingForSecond = false;
      }
      if (!displayValue.contains(".")) displayValue += ".";
    });
  }

  void _onOperator(String op) {
    setState(() {
      if (_isError) return;

      if (waitingForSecond) {
        // Two operators in a row (5 + then *): just swap to the newest one.
        opr = op;
        return;
      }

      final current = _parse(displayValue);

      if (opr != null && !justEvaluated) {
        // Chained sum: 2 + 3 + ... -> work out 2 + 3 first, then carry on.
        final result = _calculate(firstNum!, current, opr!);
        if (result == null) {
          _showError();
          return;
        }
        firstNum = result;
        displayValue = _format(result);
      } else {
        firstNum = current; // first operator of a new sum, or carrying on from "="
      }

      opr = op;
      secondNum = null;
      waitingForSecond = true;
      justEvaluated = false;
    });
  }

  void _onEquals() {
    setState(() {
      if (_isError || opr == null || firstNum == null) return;

      double left;
      double right;
      if (justEvaluated) {
        // "=" pressed again: repeat the last operation (2 + 3 = 5, = 8, = 11 ...)
        left = _parse(displayValue);
        right = secondNum!;
      } else if (waitingForSecond) {
        // "5 + =" uses the first number twice, like a phone calculator.
        left = firstNum!;
        right = firstNum!;
      } else {
        left = firstNum!;
        right = _parse(displayValue);
      }

      final result = _calculate(left, right, opr!);
      if (result == null) {
        _showError(); // divide by zero
        return;
      }

      secondNum = right;
      firstNum = result;
      displayValue = _format(result);
      waitingForSecond = false;
      justEvaluated = true;
    });
  }

  void _onPercent() {
    setState(() {
      if (_isError || waitingForSecond) return;

      double value = _parse(displayValue);
      if (opr != null && !justEvaluated && firstNum != null && (opr == "+" || opr == "-")) {
        // 200 + 10 %  means "10% of 200", so the second number becomes 20.
        value = firstNum! * value / 100;
      } else {
        value = value / 100;
      }
      displayValue = _format(_round(value));
    });
  }

  void _onToggleSign() {
    setState(() {
      if (_isError) return;
      if (waitingForSecond) {
        // "5 + then +/-" starts the second number as a negative.
        displayValue = "-0";
        waitingForSecond = false;
        return;
      }
      displayValue = displayValue.startsWith("-")
          ? displayValue.substring(1)
          : "-$displayValue";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: Colors.orange,
        title: Text(
          "Calculator".toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          children: [
            Container(
              color: Colors.black,
              height: 300,
              width: double.infinity,
              alignment: Alignment.bottomRight,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text(
                  displayValue,
                  maxLines: 1,
                  style: TextStyle(color: Colors.white, fontSize: 66),
                ),
              ),
            ),
            SizedBox(height: 24),

            Row(
              spacing: 10,

              children: [
                customBtn(
                  btnVar: "AC",
                  onTapFunction: _onClear,
                  btnColor: Colors.grey,
                ),
                SizedBox(height: 18),
                customBtn(
                  btnVar: "+/-",
                  onTapFunction: _onToggleSign,
                  btnColor: Colors.grey,
                ),
                SizedBox(height: 18),
                customBtn(
                  btnVar: "%",
                  onTapFunction: _onPercent,
                  btnColor: Colors.grey,
                ),
                SizedBox(height: 18),
                customBtn(
                  btnVar: "÷",
                  onTapFunction: () => _onOperator("/"),
                ),
                SizedBox(height: 18),
              ],
            ),
            SizedBox(height: 18),
            Row(
              spacing: 10,
              children: [
                customBtn(
                  btnVar: "7",
                  onTapFunction: () => _onDigit("7"),
                  btnColor: const Color.fromARGB(255, 28, 27, 27),
                ),
                SizedBox(height: 18),
                customBtn(
                  btnVar: "8",
                  onTapFunction: () => _onDigit("8"),
                  btnColor: const Color.fromARGB(255, 28, 27, 27),
                ),
                SizedBox(height: 18),
                customBtn(
                  btnVar: "9",
                  onTapFunction: () => _onDigit("9"),
                  btnColor: const Color.fromARGB(255, 28, 27, 27),
                ),
                SizedBox(height: 18),
                customBtn(
                  btnVar: "*",
                  onTapFunction: () => _onOperator("*"),
                ),
                SizedBox(height: 18),
              ],
            ),
            SizedBox(height: 18),
            Row(
              spacing: 10,
              children: [
                customBtn(
                  btnVar: "4",
                  onTapFunction: () => _onDigit("4"),
                  btnColor: const Color.fromARGB(255, 28, 27, 27),
                ),
                SizedBox(height: 18),
                customBtn(
                  btnVar: "5",
                  onTapFunction: () => _onDigit("5"),
                  btnColor: const Color.fromARGB(255, 28, 27, 27),
                ),
                SizedBox(height: 18),
                customBtn(
                  btnVar: "6",
                  onTapFunction: () => _onDigit("6"),
                  btnColor: const Color.fromARGB(255, 28, 27, 27),
                ),
                SizedBox(height: 18),
                customBtn(
                  btnVar: "-",
                  onTapFunction: () => _onOperator("-"),
                ),
                SizedBox(height: 18),
              ],
            ),
            SizedBox(height: 18),
            Row(
              spacing: 10,
              children: [
                customBtn(
                  btnVar: "1",
                  onTapFunction: () => _onDigit("1"),
                  btnColor: const Color.fromARGB(255, 28, 27, 27),
                ),
                SizedBox(height: 18),
                customBtn(
                  btnVar: "2",
                  onTapFunction: () => _onDigit("2"),
                  btnColor: const Color.fromARGB(255, 28, 27, 27),
                ),
                SizedBox(height: 18),
                customBtn(
                  btnVar: "3",
                  onTapFunction: () => _onDigit("3"),
                  btnColor: const Color.fromARGB(255, 28, 27, 27),
                ),
                SizedBox(height: 18),
                customBtn(
                  btnVar: "+",
                  onTapFunction: () => _onOperator("+"),
                ),
                SizedBox(height: 18),
              ],
            ),
            SizedBox(height: 18),
            Row(
              spacing: 5,
              children: [
                customBtn(
                  isStadium: true,
                  btnVar: "0",
                  onTapFunction: () => _onDigit("0"),
                  btnColor: const Color.fromARGB(255, 28, 27, 27),
                ),
                SizedBox(height: 18),
                customBtn(
                  btnColor: const Color.fromARGB(255, 28, 27, 27),
                  btnVar: ".",
                  onTapFunction: _onDecimal,
                ),
                SizedBox(height: 18),
                customBtn(btnVar: "=", onTapFunction: _onEquals),
                SizedBox(height: 18),
              ],
            ),
            SizedBox(height: 18),
          ],
        ),
      ),
    );
  }
}
