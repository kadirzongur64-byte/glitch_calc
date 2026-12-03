import 'package:flutter/material.dart';

import 'screens/game_screen.dart';
import 'theme/luftrausers_theme.dart';

void main() {
  runApp(const GlitchCalcApp());
}

class GlitchCalcApp extends StatelessWidget {
  const GlitchCalcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Glitch Calc',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: LuftrausersPalette.bgDark,
      ),
      home: const GameScreen(),
    );
  }
}
