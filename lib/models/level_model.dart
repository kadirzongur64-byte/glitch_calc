enum GameMode { classic, glitch }

class Level {
  final int levelNumber;
  final int startValue;
  final int targetValue;
  final int maxMoves;
  final List<String> activeDigits;
  final List<String> activeOperators;
  final GameMode mode;
  final String? flickeringKey; // Her hamlede bir kapanıp açılan kısa devre tuşu
  final String? stuckKey;      // Basıldığında rakamı çift yazan takılı tuş

  Level({
    required this.levelNumber,
    required this.startValue,
    required this.targetValue,
    required this.maxMoves,
    required this.activeDigits,
    required this.activeOperators,
    this.mode = GameMode.classic,
    this.flickeringKey,
    this.stuckKey,
  });
}
