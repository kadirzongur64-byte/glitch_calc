import 'package:flutter/material.dart';

import '../models/level_model.dart';
import '../services/level_generator.dart';

class GameController extends ChangeNotifier {
  late Level currentLevel;
  int currentLevelNumber = 1;

  int displayValue = 0;
  int? storedValue;
  String? pendingOperator;
  bool isEnteringNewNumber = true;

  int? heldValue;

  int remainingMoves = 0;
  bool isWon = false;
  bool isGameOver = false;
  bool isWrongAttempt = false;
  bool isImpossible = false;

  void startNewGame() {
    loadLevel(1);
  }

  void loadLevel(int levelNumber) {
    currentLevelNumber = levelNumber;
    currentLevel = LevelGenerator.generateLevel(levelNumber);
    _resetGameState();
    _checkSolvability();
  }

  void resetLevel() {
    _resetGameState();
  }

  void _resetGameState() {
    displayValue = currentLevel.startValue;
    storedValue = null;
    pendingOperator = null;
    heldValue = null;
    isEnteringNewNumber = true;
    remainingMoves = currentLevel.maxMoves;
    isWon = false;
    isGameOver = false;
    isWrongAttempt = false;
    notifyListeners();
  }

  void _checkSolvability() {
    isImpossible = !_canSolve(
      currentLevel.targetValue,
      currentLevel.maxMoves,
      currentLevel.activeDigits,
      currentLevel.activeOperators,
    );
    notifyListeners();
  }

  bool _canSolve(
    int target,
    int maxMoves,
    List<String> digits,
    List<String> ops,
  ) {
    if (digits.isEmpty) return false;

    // 1 ve 2 basamaklı yazılabilir tüm sayıları operand havuzuna ekle
    Set<int> validOperands = digits.map((d) => int.parse(d)).toSet();
    for (String d1 in digits) {
      if (d1 == '0') continue;
      for (String d2 in digits) {
        validOperands.add(int.parse('$d1$d2'));
      }
    }

    Set<int> currentReachable = Set.from(validOperands);
    if (currentReachable.contains(target)) return true;

    for (int step = 0; step < maxMoves; step++) {
      Set<int> nextReachable = Set.from(currentReachable);

      for (int val in currentReachable) {
        for (String op in ops) {
          for (int operand in validOperands) {
            int? res;
            if (op == '+') res = val + operand;
            if (op == '-') res = val - operand;
            if (op == '*') res = val * operand;
            if (op == '/' && operand != 0 && val % operand == 0) {
              res = val ~/ operand;
            }

            if (res != null) {
              if (res == target) return true;
              if (res.abs() <= 1000) {
                nextReachable.add(res);
              }
            }
          }
        }
      }
      currentReachable = nextReachable;
    }

    return currentReachable.contains(target);
  }

  void toggleHold() {
    if (isWon || isGameOver) return;
    if (heldValue == null) {
      heldValue = displayValue;
      displayValue = 0;
      storedValue = null;
      pendingOperator = null;
      isEnteringNewNumber = true;
    } else {
      heldValue = null;
    }
    notifyListeners();
  }

  void useHeldValue() {
    if (isWon || isGameOver || heldValue == null || remainingMoves <= 0) return;
    displayValue = heldValue!;
    isEnteringNewNumber = false;
    notifyListeners();
  }

  void pressDigit(String digit) {
    if (isWon || isGameOver || remainingMoves <= 0) return;
    if (!currentLevel.activeDigits.contains(digit)) return;

    isWrongAttempt = false;
    if (isEnteringNewNumber) {
      displayValue = int.parse(digit);
      isEnteringNewNumber = false;
    } else {
      if (displayValue.abs() < 99999) {
        displayValue = int.parse('$displayValue$digit');
      }
    }
    notifyListeners();
  }

  void pressOperator(String op) {
    if (isWon || isGameOver || remainingMoves <= 0) return;
    if (!currentLevel.activeOperators.contains(op)) return;

    isWrongAttempt = false;
    if (storedValue != null &&
        pendingOperator != null &&
        !isEnteringNewNumber) {
      _calculateResult();
    } else {
      storedValue = displayValue;
    }

    pendingOperator = op;
    isEnteringNewNumber = true;
    remainingMoves--;
    if (remainingMoves <= 0 && displayValue != currentLevel.targetValue) {
      isGameOver = true;
    }
    notifyListeners();
  }

  void pressEquals() {
    if (isWon || isGameOver || pendingOperator == null || storedValue == null) {
      return;
    }
    _calculateResult();
    pendingOperator = null;
    storedValue = null;
    isEnteringNewNumber = true;
    notifyListeners();
  }

  void _calculateResult() {
    if (storedValue == null || pendingOperator == null) return;
    int a = storedValue!;
    int b = displayValue;

    switch (pendingOperator) {
      case '+':
        displayValue = a + b;
        break;
      case '-':
        displayValue = a - b;
        break;
      case '*':
        displayValue = a * b;
        break;
      case '/':
        if (b != 0 && a % b == 0) {
          displayValue = a ~/ b;
        }
        break;
    }
  }

  void pressEnter() {
    if (isWon || isGameOver) return;

    if (storedValue != null && pendingOperator != null) {
      _calculateResult();
      pendingOperator = null;
      storedValue = null;
      isEnteringNewNumber = true;
    }

    if (displayValue == currentLevel.targetValue) {
      isWon = true;
      isWrongAttempt = false;
    } else {
      isWrongAttempt = true;
      if (remainingMoves <= 0) {
        isGameOver = true;
      }
    }
    notifyListeners();
  }

  void nextLevel() {
    loadLevel(currentLevelNumber + 1);
    notifyListeners();
  }

  void skipLevel() {
    loadLevel(currentLevelNumber + 1);
    notifyListeners();
  }
}
