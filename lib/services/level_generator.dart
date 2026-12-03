import 'dart:math';

import '../models/level_model.dart';

class LevelGenerator {
  static final Random _rng = Random();

  static const List<String> allDigits = [
    '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
  ];

  static Level generateLevel(
    int levelNumber, {
    GameMode mode = GameMode.classic,
    bool skipTutorial = false,
  }) {
    // Klasik Mod 1. Bölüm Öğreticisi (Sadece daha önce tamamlanmadıysa)
    if (!skipTutorial && mode == GameMode.classic && levelNumber == 1) {
      return Level(
        levelNumber: 1,
        startValue: 0,
        targetValue: 10,
        maxMoves: 4,
        activeDigits: ['2', '3'],
        activeOperators: ['+', '*'],
        mode: GameMode.classic,
      );
    }

    // Glitch Modu 1. Bölüm Öğreticisi (Sadece daha önce tamamlanmadıysa)
    if (!skipTutorial && mode == GameMode.glitch && levelNumber == 1) {
      return Level(
        levelNumber: 1,
        startValue: 0,
        targetValue: 26,
        maxMoves: 3,
        activeDigits: ['2', '4'],
        activeOperators: ['+', '*'],
        mode: GameMode.glitch,
        flickeringKey: '4',
        stuckKey: '2',
      );
    }

    for (int outerAttempt = 0; outerAttempt < 80; outerAttempt++) {
      List<String> shuffledDigits = List.from(allDigits)..shuffle(_rng);
      int digitCount = _rng.nextInt(3) + 2;
      List<String> activeDigits = shuffledDigits.take(digitCount).toList();

      if (!activeDigits.any((d) => d != '0')) {
        activeDigits[0] = '1';
      }

      List<String> baseOps = ['+', '-'];
      List<String> activeOperators = [baseOps[_rng.nextInt(baseOps.length)]];

      if (_rng.nextBool()) activeOperators.add('*');
      if (_rng.nextBool() && levelNumber >= 3) activeOperators.add('/');

      List<String> nonZeroDigits = activeDigits.where((d) => d != '0').toList();
      if (nonZeroDigits.isEmpty) nonZeroDigits = ['1'];

      List<int> possibleOperands = nonZeroDigits.map((e) => int.parse(e)).toList();
      if (levelNumber >= 2) {
        for (String d1 in nonZeroDigits) {
          for (String d2 in activeDigits) {
            possibleOperands.add(int.parse('$d1$d2'));
          }
        }
      }

      int targetSteps = min(2 + (levelNumber ~/ 3), 5);
      int current = possibleOperands[_rng.nextInt(possibleOperands.length)];
      int stepsDone = 0;
      int safetyCounter = 0;

      while (stepsDone < targetSteps && safetyCounter < 100) {
        safetyCounter++;
        String op = activeOperators[_rng.nextInt(activeOperators.length)];
        int operand = possibleOperands[_rng.nextInt(possibleOperands.length)];

        if (op == '+') {
          if (current + operand <= 999) {
            current += operand;
            stepsDone++;
          }
        } else if (op == '-') {
          if (current - operand > 0) {
            current -= operand;
            stepsDone++;
          }
        } else if (op == '*') {
          if (operand > 1 && (current * operand) <= 600) {
            current *= operand;
            stepsDone++;
          }
        } else if (op == '/') {
          if (operand > 1 && current % operand == 0 && (current ~/ operand) > 0) {
            current ~/= operand;
            stepsDone++;
          }
        }
      }

      bool isTrivial = current <= 0 ||
          activeDigits.contains(current.toString()) ||
          possibleOperands.contains(current);

      if (stepsDone == targetSteps && !isTrivial) {
        String? flickeringKey;
        String? stuckKey;

        if (mode == GameMode.glitch) {
          if (activeDigits.length >= 2) {
            flickeringKey = activeDigits[_rng.nextInt(activeDigits.length)];
          }
          final candidates = activeDigits
              .where((d) => d != '0' && d != flickeringKey)
              .toList();
          if (candidates.isNotEmpty) {
            stuckKey = candidates[_rng.nextInt(candidates.length)];
          }

          if (!_canSolveWithGlitch(
            target: current,
            maxMoves: targetSteps + 1,
            digits: activeDigits,
            ops: activeOperators,
            flickeringKey: flickeringKey,
            stuckKey: stuckKey,
          )) {
            continue;
          }
        }

        return Level(
          levelNumber: levelNumber,
          startValue: 0,
          targetValue: current,
          maxMoves: targetSteps + 1,
          activeDigits: activeDigits,
          activeOperators: activeOperators,
          mode: mode,
          flickeringKey: flickeringKey,
          stuckKey: stuckKey,
        );
      }
    }

    return Level(
      levelNumber: levelNumber,
      startValue: 0,
      targetValue: 27,
      maxMoves: 3,
      activeDigits: ['2', '5'],
      activeOperators: ['+', '*'],
      mode: mode,
      flickeringKey: mode == GameMode.glitch ? '5' : null,
      stuckKey: mode == GameMode.glitch ? '2' : null,
    );
  }

  static bool _canSolveWithGlitch({
    required int target,
    required int maxMoves,
    required List<String> digits,
    required List<String> ops,
    String? flickeringKey,
    String? stuckKey,
  }) {
    List<int> buildNumbersForMove(int moveIndex) {
      final availableDigits = digits.where((d) {
        if (flickeringKey == d && moveIndex % 2 == 0) return false;
        return true;
      }).toList();

      final List<String> tokens = availableDigits
          .map((d) => (stuckKey == d) ? '$d$d' : d)
          .toList();

      Set<int> nums = {};
      for (String t1 in tokens) {
        int v1 = int.parse(t1);
        if (v1 > 0 || t1 == '0') nums.add(v1);
        for (String t2 in tokens) {
          final combined = '$t1$t2';
          if (combined.length <= 3) {
            nums.add(int.parse(combined));
          }
        }
      }
      return nums.toList();
    }

    Set<int> currentStates = buildNumbersForMove(0).toSet();
    if (currentStates.contains(target)) return true;

    for (int move = 1; move <= maxMoves; move++) {
      Set<int> nextStates = {};
      final operandsForThisMove = buildNumbersForMove(move);

      for (int val in currentStates) {
        for (String op in ops) {
          for (int operand in operandsForThisMove) {
            int? res;
            if (op == '+') res = val + operand;
            if (op == '-') res = val - operand;
            if (op == '*') res = val * operand;
            if (op == '/' && operand != 0 && val % operand == 0) {
              res = val ~/ operand;
            }

            if (res != null) {
              if (res == target) return true;
              if (res >= 0 && res <= 999) {
                nextStates.add(res);
              }
            }
          }
        }
      }
      currentStates = nextStates;
    }

    return currentStates.contains(target);
  }
}
