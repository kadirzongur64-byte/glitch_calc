import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/level_model.dart';
import '../theme/luftrausers_theme.dart';
import 'game_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  void _startMode(BuildContext context, GameMode mode) {
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameScreen(mode: mode),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuftrausersPalette.bgDark,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Terminal Başlık Kartı
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: LuftrausersPalette.screenDark,
                      border: Border.all(
                        color: LuftrausersPalette.oliveLight,
                        width: 4,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'GLITCH CALC',
                          textAlign: TextAlign.center,
                          style: pixelTextStyle(
                            size: 24,
                            color: LuftrausersPalette.khakiCream,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'SYS.VER 2.0 // MOD SEÇİMİ',
                          textAlign: TextAlign.center,
                          style: pixelTextStyle(
                            size: 9,
                            color: LuftrausersPalette.oliveLight,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 36),

                  // 1. Klasik Mod Butonu
                  PixelButton(
                    onPressed: () => _startMode(context, GameMode.classic),
                    backgroundColor: LuftrausersPalette.khakiCream,
                    borderColor: LuftrausersPalette.oliveLight,
                    padding: const EdgeInsets.symmetric(
                      vertical: 18,
                      horizontal: 16,
                    ),
                    child: Column(
                      children: [
                        Text(
                          'KLASİK MOD',
                          style: pixelTextStyle(
                            size: 16,
                            color: LuftrausersPalette.bgDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'SAF BULMACA + ÖĞRETİCİ',
                          style: pixelTextStyle(
                            size: 8,
                            color: LuftrausersPalette.oliveDark,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 2. Glitch Modu Butonu
                  PixelButton(
                    onPressed: () => _startMode(context, GameMode.glitch),
                    backgroundColor: LuftrausersPalette.alertSepia,
                    borderColor: LuftrausersPalette.khakiCream,
                    padding: const EdgeInsets.symmetric(
                      vertical: 18,
                      horizontal: 16,
                    ),
                    child: Column(
                      children: [
                        Text(
                          'GLITCH MODU',
                          style: pixelTextStyle(
                            size: 16,
                            color: LuftrausersPalette.khakiCream,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'KISA DEVRE + TAKILI TUŞ + OVERCLOCK',
                          textAlign: TextAlign.center,
                          style: pixelTextStyle(
                            size: 8,
                            color: LuftrausersPalette.bgDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
