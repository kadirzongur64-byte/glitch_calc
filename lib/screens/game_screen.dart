import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/game_controller.dart';
import '../theme/luftrausers_theme.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController _controller;
  int _tutorialStep = 0;

  final List<String> keypad = [
    '7', '8', '9', '/',
    '4', '5', '6', '*',
    '1', '2', '3', '-',
    'C', '0', '=', '+',
  ];

  // 'INFO' adımları: Sadece bilgi verir, ekrandaki kutuya dokununca geçer.
  // Diğer adımlar: İlgili tuşa basılmasını bekler.
  final _tutorialSteps = [
    {
      'type': 'INFO',
      'focus': 'TARGET',
      'hint': 'BU HEDEF. BU SAYIYI ELDE ETMEN LAZIM. (DOKUN)',
    },
    {
      'type': 'INFO',
      'focus': 'MOVES',
      'hint': 'BU HAMLE SAYIN. SINIRIN BU KADAR. (DOKUN)',
    },
    {
      'type': 'INFO',
      'focus': 'OPS',
      'hint': 'HER İŞLEM TUŞU (+, -, *, /) BİR HAMLE HARCAR. (DOKUN)',
    },
    {
      'type': 'INFO',
      'focus': 'BROKEN',
      'hint': 'KIRIK TUŞLAR BOZUKTUR, ÇALIŞMAZ. (DOKUN)',
    },
    {
      'type': 'ACTION',
      'key': '2',
      'focus': 'KEY',
      'hint': 'ŞİMDİ BAŞLAYALIM: [2] TUŞUNA BAS',
    },
    {
      'type': 'ACTION',
      'key': '+',
      'focus': 'KEY',
      'hint': '[+] TUŞUNA BAS (1 HAMLE GİDECEK)',
    },
    {
      'type': 'ACTION',
      'key': '3',
      'focus': 'KEY',
      'hint': '[3] TUŞUNA BAS',
    },
    {
      'type': 'ACTION',
      'key': '=',
      'focus': 'KEY',
      'hint': 'SONUCU GÖRMEK İÇİN [=] TUŞUNA BAS',
    },
    {
      'type': 'INFO',
      'focus': 'HOLD',
      'hint': 'BU SABİTLEME ÖZELLİĞİ. SAYIYI HAFIZADA TUTAR. (DOKUN)',
    },
    {
      'type': 'ACTION',
      'key': 'HOLD',
      'focus': 'HOLD',
      'hint': '5 SAYISINI SAKLAMAK İÇİN [SABİTLE] BAS',
    },
    {
      'type': 'ACTION',
      'key': '2',
      'focus': 'KEY',
      'hint': 'BİR 5 DAHA YAPALIM: [2] BAS',
    },
    {
      'type': 'ACTION',
      'key': '+',
      'focus': 'KEY',
      'hint': '[+] TUŞUNA BAS',
    },
    {
      'type': 'ACTION',
      'key': '3',
      'focus': 'KEY',
      'hint': '[3] TUŞUNA BAS',
    },
    {
      'type': 'ACTION',
      'key': '=',
      'focus': 'KEY',
      'hint': '[=] TUŞUNA BAS',
    },
    {
      'type': 'ACTION',
      'key': '+',
      'focus': 'KEY',
      'hint': 'SABİTİ EKLEMEK İÇİN [+] BAS',
    },
    {
      'type': 'ACTION',
      'key': 'USE',
      'focus': 'USE',
      'hint': 'HAFIZADAKİ 5 İÇİN [KULLAN] BAS',
    },
    {
      'type': 'ACTION',
      'key': 'ENTER',
      'focus': 'ENTER',
      'hint': '10 OLDU! BİTİRMEK İÇİN [ENTER] BAS',
    },
  ];

  @override
  void initState() {
    super.initState();
    _controller = GameController()..addListener(() => setState(() {}));
    _controller.startNewGame();
  }

  bool _isKeyActive(String key) {
    if (key == '=' || key == 'C') return true;
    if (['+', '-', '*', '/'].contains(key)) {
      return _controller.currentLevel.activeOperators.contains(key);
    }
    return _controller.currentLevel.activeDigits.contains(key);
  }

  Map<String, String>? get _currentTutorial {
    if (_controller.currentLevelNumber != 1 || _controller.isWon) return null;
    if (_tutorialStep >= _tutorialSteps.length) return null;
    return _tutorialSteps[_tutorialStep];
  }

  void _advanceTutorialIfInfo() {
    final step = _currentTutorial;
    if (step != null && step['type'] == 'INFO') {
      setState(() {
        _tutorialStep++;
      });
    }
  }

  void _advanceTutorialAction(String actionKey) {
    final step = _currentTutorial;
    if (step != null &&
        step['type'] == 'ACTION' &&
        step['key'] == actionKey) {
      _tutorialStep++;
    }
  }

  void _onKeyPress(String key) {
    HapticFeedback.lightImpact();

    if (key == 'C') {
      _controller.resetLevel();
      if (_controller.currentLevelNumber == 1) {
        _tutorialStep = 0;
      }
      return;
    }

    // Bilgi adımındayken tuşa basılmasını engelle, önce bilgiyi okusun
    if (_currentTutorial?['type'] == 'INFO') return;

    _advanceTutorialAction(key);

    if (key == '=') {
      _controller.pressEquals();
    } else if (['+', '-', '*', '/'].contains(key)) {
      _controller.pressOperator(key);
    } else {
      _controller.pressDigit(key);
    }
  }

  @override
  Widget build(BuildContext context) {
    final level = _controller.currentLevel;
    final tut = _currentTutorial;
    final isInfoStep = tut?['type'] == 'INFO';
    final expectedKey = isInfoStep ? null : tut?['key'];
    final focusArea = tut?['focus'];

    return Scaffold(
      backgroundColor: LuftrausersPalette.bgDark,
      appBar: AppBar(
        title: Text(
          'LVL ${level.levelNumber}',
          style: pixelTextStyle(size: 14, color: LuftrausersPalette.khakiCream),
        ),
        centerTitle: true,
        backgroundColor: LuftrausersPalette.bgDark,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              Icons.skip_next,
              color: LuftrausersPalette.khakiCream,
            ),
            onPressed: _controller.skipLevel,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SafeArea(
            child: Column(
              children: [
                // Üst Hesap Makinesi Ekranı
                Expanded(
                  flex: 3,
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: LuftrausersPalette.screenDark,
                      border: Border.all(
                        color: _controller.isWrongAttempt
                            ? LuftrausersPalette.alertSepia
                            : LuftrausersPalette.oliveLight,
                        width: 4,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // HEDEF göstergesi
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: focusArea == 'TARGET'
                                    ? LuftrausersPalette.khakiCream
                                    : Colors.transparent,
                                border: focusArea == 'TARGET'
                                    ? Border.all(
                                        color: LuftrausersPalette.alertSepia,
                                        width: 2,
                                      )
                                    : null,
                              ),
                              child: Text(
                                'HEDEF: ${level.targetValue}',
                                style: pixelTextStyle(
                                  size: 11,
                                  color: focusArea == 'TARGET'
                                      ? LuftrausersPalette.bgDark
                                      : LuftrausersPalette.khakiCream,
                                ),
                              ),
                            ),
                            // HAMLE göstergesi
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: focusArea == 'MOVES'
                                    ? LuftrausersPalette.khakiCream
                                    : Colors.transparent,
                                border: focusArea == 'MOVES'
                                    ? Border.all(
                                        color: LuftrausersPalette.alertSepia,
                                        width: 2,
                                      )
                                    : null,
                              ),
                              child: Text(
                                'HAMLE: ${_controller.remainingMoves}',
                                style: pixelTextStyle(
                                  size: 11,
                                  color: focusArea == 'MOVES'
                                      ? LuftrausersPalette.bgDark
                                      : (_controller.remainingMoves <= 1
                                          ? LuftrausersPalette.alertSepia
                                          : LuftrausersPalette.khakiCream),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (_controller.heldValue != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: LuftrausersPalette.oliveDark,
                                  border: Border.all(
                                    color: LuftrausersPalette.khakiCream,
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.push_pin,
                                      size: 14,
                                      color: LuftrausersPalette.khakiCream,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${_controller.heldValue}',
                                      style: pixelTextStyle(
                                        size: 12,
                                        color: LuftrausersPalette.khakiCream,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              const SizedBox.shrink(),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '${_controller.displayValue}',
                                    style: pixelTextStyle(
                                      size: 38,
                                      color: _controller.isWrongAttempt
                                          ? LuftrausersPalette.alertSepia
                                          : LuftrausersPalette.khakiCream,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Durum / Tutorial Kutusu (Bilgi adımlarında tıklanabilir)
                        if (_controller.isWon)
                          SizedBox(
                            width: double.infinity,
                            child: PixelButton(
                              onPressed: _controller.nextLevel,
                              backgroundColor: LuftrausersPalette.khakiCream,
                              borderColor: LuftrausersPalette.oliveLight,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                'DEVAM',
                                textAlign: TextAlign.center,
                                style: pixelTextStyle(
                                  size: 12,
                                  color: LuftrausersPalette.bgDark,
                                ),
                              ),
                            ),
                          )
                        else if (_controller.isGameOver)
                          SizedBox(
                            width: double.infinity,
                            child: PixelButton(
                              onPressed: () {
                                _controller.resetLevel();
                                if (_controller.currentLevelNumber == 1) {
                                  _tutorialStep = 0;
                                }
                              },
                              backgroundColor: LuftrausersPalette.alertSepia,
                              borderColor: LuftrausersPalette.khakiCream,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                'TEKRAR',
                                textAlign: TextAlign.center,
                                style: pixelTextStyle(
                                  size: 12,
                                  color: LuftrausersPalette.khakiCream,
                                ),
                              ),
                            ),
                          )
                        else if (tut != null)
                          GestureDetector(
                            onTap: isInfoStep ? _advanceTutorialIfInfo : null,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isInfoStep
                                    ? LuftrausersPalette.khakiCream
                                    : LuftrausersPalette.oliveDark,
                                border: Border.all(
                                  color: LuftrausersPalette.alertSepia,
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                tut['hint']!,
                                textAlign: TextAlign.center,
                                style: pixelTextStyle(
                                  size: 8,
                                  color: isInfoStep
                                      ? LuftrausersPalette.bgDark
                                      : LuftrausersPalette.khakiCream,
                                ),
                              ),
                            ),
                          )
                        else if (_controller.isImpossible)
                          Text(
                            'ÇÖZÜMSÜZ',
                            style: pixelTextStyle(
                              size: 10,
                              color: LuftrausersPalette.oliveLight,
                            ),
                          )
                        else
                          const SizedBox(height: 14),
                      ],
                    ),
                  ),
                ),

                // Sabitleme Butonları
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: PixelButton(
                          onPressed: isInfoStep
                              ? null
                              : () {
                                  HapticFeedback.lightImpact();
                                  _advanceTutorialAction('HOLD');
                                  _controller.toggleHold();
                                },
                          backgroundColor: (expectedKey == 'HOLD' ||
                                  focusArea == 'HOLD')
                              ? LuftrausersPalette.khakiCream
                              : (_controller.heldValue == null
                                  ? LuftrausersPalette.oliveMid
                                  : LuftrausersPalette.khakiCream),
                          borderColor: (expectedKey == 'HOLD' ||
                                  focusArea == 'HOLD')
                              ? LuftrausersPalette.alertSepia
                              : LuftrausersPalette.oliveLight,
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 6,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _controller.heldValue == null
                                    ? Icons.push_pin
                                    : Icons.pin_drop,
                                size: 14,
                                color: LuftrausersPalette.bgDark,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _controller.heldValue == null
                                    ? 'SABİTLE'
                                    : 'KALDIR',
                                style: pixelTextStyle(
                                  size: 9,
                                  color: LuftrausersPalette.bgDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PixelButton(
                          onPressed: (!isInfoStep &&
                                  _controller.heldValue != null)
                              ? () {
                                  _advanceTutorialAction('USE');
                                  _controller.useHeldValue();
                                }
                              : null,
                          backgroundColor: (expectedKey == 'USE' ||
                                  focusArea == 'HOLD')
                              ? LuftrausersPalette.khakiCream
                              : (_controller.heldValue != null
                                  ? LuftrausersPalette.oliveMid
                                  : LuftrausersPalette.screenDark),
                          borderColor: (expectedKey == 'USE' ||
                                  focusArea == 'HOLD')
                              ? LuftrausersPalette.alertSepia
                              : (_controller.heldValue != null
                                  ? LuftrausersPalette.khakiCream
                                  : LuftrausersPalette.oliveDark),
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 6,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.call_received,
                                size: 14,
                                color: _controller.heldValue != null
                                    ? LuftrausersPalette.bgDark
                                    : LuftrausersPalette.oliveDark,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'KULLAN',
                                style: pixelTextStyle(
                                  size: 9,
                                  color: _controller.heldValue != null
                                      ? LuftrausersPalette.bgDark
                                      : LuftrausersPalette.oliveDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 16 Tuş Takımı
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1.12,
                      ),
                      itemCount: keypad.length,
                      itemBuilder: (context, index) {
                        final key = keypad[index];
                        final active = _isKeyActive(key);
                        final isOperator =
                            ['+', '-', '*', '/', '='].contains(key);
                        final isTutorialTarget = expectedKey == key;
                        final isHighlightedGroup =
                            (focusArea == 'OPS' && active && isOperator) ||
                            (focusArea == 'BROKEN' && !active);

                        Color bgColor;
                        Color borderColor;
                        Color textColor;

                        if (!active) {
                          bgColor = LuftrausersPalette.oliveDark;
                          borderColor = isHighlightedGroup
                              ? LuftrausersPalette.alertSepia
                              : LuftrausersPalette.oliveMid;
                          textColor = LuftrausersPalette.screenDark;
                        } else if (isTutorialTarget || isHighlightedGroup) {
                          bgColor = LuftrausersPalette.khakiCream;
                          borderColor = LuftrausersPalette.alertSepia;
                          textColor = LuftrausersPalette.bgDark;
                        } else if (isOperator) {
                          bgColor = LuftrausersPalette.khakiCream;
                          borderColor = LuftrausersPalette.oliveLight;
                          textColor = LuftrausersPalette.bgDark;
                        } else {
                          bgColor = LuftrausersPalette.oliveMid;
                          borderColor = LuftrausersPalette.khakiCream;
                          textColor = LuftrausersPalette.bgDark;
                        }

                        return PixelButton(
                          onPressed: (active && !isInfoStep)
                              ? () => _onKeyPress(key)
                              : null,
                          backgroundColor: bgColor,
                          borderColor: borderColor,
                          isStrikethrough: !active,
                          brokenVariant: key.codeUnitAt(0) % 3,
                          child: Text(
                            key,
                            style: pixelTextStyle(
                              size: 18,
                              color: textColor,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // ENTER Butonu
                Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    bottom: 12,
                    top: 2,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: PixelButton(
                      onPressed: isInfoStep
                          ? null
                          : () {
                              HapticFeedback.mediumImpact();
                              _advanceTutorialAction('ENTER');
                              _controller.pressEnter();
                            },
                      backgroundColor: LuftrausersPalette.khakiCream,
                      borderColor: expectedKey == 'ENTER'
                          ? LuftrausersPalette.alertSepia
                          : LuftrausersPalette.oliveLight,
                      child: Text(
                        'ENTER',
                        style: pixelTextStyle(
                          size: 14,
                          color: LuftrausersPalette.bgDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
