# Flutter Calculator

A basic calculator app built with Flutter. I designed the screen first (black background, orange operator buttons, round keys), then wrote the logic so every button actually works.

<!-- Add a screenshot here once you have one:
![Calculator screenshot](screenshots/calculator.png)
-->

## What it does

- Addition, subtraction, multiplication and division
- Decimal numbers
- `+/-` to flip the sign, `%` for percentages, `AC` to clear everything
- Chained sums: `2 + 3 + 4 =` gives 9, because it works out each step as you press the next operator
- Press `=` again to repeat the last operation (`2 + 3 = = =` goes 5, 8, 11)
- Changing your mind works: `5 + *` just swaps `+` for `*`
- Dividing by zero shows `Error` instead of crashing. The next number you type starts fresh.
- No floating point junk: `0.1 + 0.2` shows `0.3`, not `0.30000000000000004`

### How `%` works

It follows the usual phone calculator behaviour:

- `50 %` becomes `0.5`
- `200 + 10 %` becomes `220`, because the 10% is taken from the 200
- With `*` and `/`, it just divides by 100. So `200 * 10 %` is 20.

## Running it

You need Flutter installed ([install guide](https://docs.flutter.dev/get-started/install)). The code uses `Row(spacing: ...)`, so use a fairly recent version.

```bash
git clone https://github.com/<your-username>/<repo-name>.git
cd <repo-name>
flutter pub get
flutter run
```

## Project structure

```
lib/
├── main.dart                         # app entry point
├── screens/
│   └── calculator_ui_screen.dart     # the screen + all the calculator logic
└── widgets/
    └── custom_btn.dart               # the round button used for every key
```

## How the logic works

The screen is a `StatefulWidget` and keeps track of a few things:

- `displayValue`: the text on screen
- `firstNum`, `opr`: the number and operator waiting to be used
- `secondNum`: the last number used, so repeating `=` works
- `waitingForSecond`: true right after you press an operator, so the next digit starts a new number
- `justEvaluated`: true right after `=`, so the next digit starts a brand new sum

Each button calls one small method (`_onDigit`, `_onOperator`, `_onEquals`, and so on), which updates those variables inside `setState`. The actual maths lives in `_calculate`, and results are rounded to 12 significant digits to hide floating point noise.
