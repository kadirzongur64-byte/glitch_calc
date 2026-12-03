import 'dart:math';

import '../models/level_model.dart';

class LevelGenerator {
  static final Random _rng = Random();

  static const List<String> allDigits = [
    '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
  ];

  static Level generateLevel(int levelNumber) {
    // 1. Bölüm için sabit, öğretici başlangıç seviyesi (Tutorial korunur)
    if (levelNumber == 1) {
      return Level(
        levelNumber: 1,
        startValue: 0,
        targetValue: 10,
        maxMoves: 4,
        activeDigits: ['2', '3'],
        activeOperators: ['+', '*'],
      );
    }

    // Dış döngü: Geçerli ve tek tuşla çözülemeyen bir bölüm üretene kadar dener
    for (int outerAttempt = 0; outerAttempt < 50; outerAttempt++) {
      List<String> shuffledDigits = List.from(allDigits)..shuffle(_rng);
      int digitCount = _rng.nextInt(3) + 2; // 2 ile 4 arası aktif rakam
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
      int safetyCounter = 0; // Sonsuz döngü ve donmayı önleyen sayaç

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

      // Hedef sayı 0 olmamalı ve tek tuşla/basamakla doğrudan elde edilememeli
      bool isTrivial = current <= 0 ||
          activeDigits.contains(current.toString()) ||
          possibleOperands.contains(current);

      if (stepsDone == targetSteps && !isTrivial) {
        return Level(
          levelNumber: levelNumber,
          startValue: 0,
          targetValue: current,
          maxMoves: targetSteps + 1,
          activeDigits: activeDigits,
          activeOperators: activeOperators,
        );
      }
    }

    // Olağanüstü durumda güvenli varsayılan bölüm
    return Level(
      levelNumber: levelNumber,
      startValue: 0,
      targetValue: 14,
      maxMoves: 3,
      activeDigits: ['2', '5'],
      activeOperators: ['+', '*'],
    );
  }
}
