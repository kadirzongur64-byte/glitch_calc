class Level {
  final int levelNumber;
  final int startValue;
  final int targetValue;
  final int maxMoves;
  final List<String> activeDigits; // Örn: ['1', '3', '5']
  final List<String> activeOperators; // Örn: ['+', '*']

  Level({
    required this.levelNumber,
    required this.startValue,
    required this.targetValue,
    required this.maxMoves,
    required this.activeDigits,
    required this.activeOperators,
  });
}
