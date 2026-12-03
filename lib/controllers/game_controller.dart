import 'dart:math';
import 'package:flutter/material.dart';

import '../models/level_model.dart';
import '../services/level_generator.dart';

class GameController extends ChangeNotifier {
  final GameMode mode;
  final Random _rng = Random();

  GameController({this.mode = GameMode.classic});

  late Level currentLevel;
  int currentLevelNumber = 1;
  bool isTutorialCompleted = false;

  int displayValue = 0;
  int? storedValue;
  String? pendingOperator;
  bool isEnteringNewNumber = true;

  int? heldValue;

  int remainingMoves = 0;
  int movesTaken = 0;
  int score = 0;
  int streak = 0;
  bool overclockUsed = false;
  late List<String> runtimeActiveDigits;

  bool isWon = false;
  bool isGameOver = false;
  bool isWrongAttempt = false;
  bool isImpossible = false;

  void startNewGame({bool skipTutorial = false}) {
    isTutorialCompleted = skipTutorial;
    score = 0;
    streak = 0;
    loadLevel(1);
  }

  void loadLevel(int levelNumber) {
    currentLevelNumber = levelNumber;
    currentLevel = LevelGenerator.generateLevel(
      levelNumber,
      mode: mode,
      skipTutorial: isTutorialCompleted,
    );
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
    movesTaken = 0;
    overclockUsed = false;
    runtimeActiveDigits = List.from(currentLevel.activeDigits);
    isWon = false;
    isGameOver = false;
    isWrongAttempt = false;
    notifyListeners();
  }

  bool isKeyFlickeredOff(String key) {
    if (mode != GameMode.glitch) return false;
    if (currentLevel.flickeringKey != key) return false;
    return movesTaken % 2 == 0;
  }

  bool isKeyAvailable(String key) {
    if (key == '=' || key == 'C') return true;
    if (['+', '-', '*', '/'].contains(key)) {
      return currentLevel.activeOperators.contains(key);
    }
    if (!runtimeActiveDigits.contains(key)) return false;
    if (isKeyFlickeredOff(key)) return false;
    return true;
  }

  void triggerOverclock() {
    if (mode != GameMode.glitch || overclockUsed || isWon || isGameOver) return;
    if (runtimeActiveDigits.length <= 1) return;

    overclockUsed = true;
    remainingMoves += 2;
    final removedIndex = _rng.nextInt(runtimeActiveDigits.length);
    runtimeActiveDigits.removeAt(removedIndex);
    notifyListeners();
  }

  void _checkSolvability() {
    isImpossible = !_canSolve(
      currentLevel.targetValue,
      currentLevel.maxMoves,
      runtimeActiveDigits,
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
    if (!isKeyAvailable(digit)) return;

    isWrongAttempt = false;
    final String input = (mode == GameMode.glitch && currentLevel.stuckKey == digit)
        ? '$digit$digit'
        : digit;

    if (isEnteringNewNumber) {
      displayValue = int.parse(input);
      isEnteringNewNumber = false;
    } else {
      if (displayValue.abs() < 9999) {
        displayValue = int.parse('$displayValue$input');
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
    movesTaken++;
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
      isTutorialCompleted = true;
      streak++;
      score += (remainingMoves + 1) * 100 * streak;
    } else {
      isWrongAttempt = true;
      streak = 0;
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
    streak = 0;
    loadLevel(currentLevelNumber + 1);
    notifyListeners();
  }
}
