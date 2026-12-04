import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'gempa_game5.dart';
import 'pause_game.dart';
import 'scoring_page.dart';

class GempaGame4Page extends StatefulWidget {
  final int health;
  final int userLevel;

  const GempaGame4Page({
    super.key,
    required this.health,
    required this.userLevel,
  });

  @override
  State<GempaGame4Page> createState() => _GempaGame4PageState();
}

class _GempaGame4PageState extends State<GempaGame4Page> {
  static const int _currentQuestionStep = 4;
  static const int _totalQuestions = 5;
  static const Color _asanaBlue = Color(0xFF146399);

  late int _health;
  bool _isSwitchOff = false;
  bool _isTvOn = true;
  bool _isFinished = false;
  Timer? _tvTimer;

  bool _showWrongIndicator = false;
  int _wrongAttemptToken = 0;
  Timer? _wrongIndicatorTimer;

  @override
  void initState() {
    super.initState();
    _health = widget.health;
  }

  @override
  void dispose() {
    _tvTimer?.cancel();
    _wrongIndicatorTimer?.cancel();
    super.dispose();
  }

  void _triggerWrongIndicator() {
    _wrongIndicatorTimer?.cancel();
    final currentToken = ++_wrongAttemptToken;

    setState(() {
      _showWrongIndicator = true;
    });

    _wrongIndicatorTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted && _wrongAttemptToken == currentToken) {
        setState(() {
          _showWrongIndicator = false;
        });
      }
    });
  }

  void _onSaklarPressed() {
    if (_isSwitchOff || _isFinished) return;

    _wrongIndicatorTimer?.cancel();
    setState(() {
      _showWrongIndicator = false;
      _isSwitchOff = true;
      _isTvOn = false;
    });

    _tvTimer?.cancel();
    Timer(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _isFinished = true;
        });

        Timer(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => GempaGame5Page(
                  health: _health,
                  userLevel: widget.userLevel,
                ),
              ),
            );
          }
        });
      }
    });
  }

  void _onTvPressed() {
    if (_isSwitchOff || !_isTvOn || _isFinished) return;

    setState(() {
      _isTvOn = false;
    });

    _tvTimer?.cancel();
    _tvTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && !_isSwitchOff) {
        setState(() {
          _isTvOn = true;
          _health--;
        });

        if (_health <= 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ScoringPage(
                health: 0,
                currentLevel: widget.userLevel,
                isGempaGame: true,
              ),
            ),
          );
        } else {
          _triggerWrongIndicator();
        }
      }
    });
  }

  Widget _buildStepProgressBar() {
    final double beginProgress = (_currentQuestionStep - 1)
        .clamp(0, _totalQuestions)
        .toDouble();
    final double endProgress = _currentQuestionStep.toDouble();

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: beginProgress, end: endProgress),
      duration: const Duration(milliseconds: 1350),
      curve: Curves.easeInOutCubic,
      builder: (context, animatedStep, _) {
        final double fillFraction =
            ((animatedStep - 1.0) / (_totalQuestions - 1)).clamp(0.0, 1.0);

        return SizedBox(
          height: 30,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                left: 14,
                right: 14,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: fillFraction,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFADA32),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_totalQuestions, (index) {
                  final int stepNumber = index + 1;
                  final bool isCurrent = stepNumber == _currentQuestionStep;
                  final bool isReached = animatedStep >= stepNumber - 0.08;

                  final Color circleColor = isReached
                      ? const Color(0xFFFADA32)
                      : const Color(0xFFD8E4EC);

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: circleColor,
                      shape: BoxShape.circle,
                      boxShadow: isCurrent && isReached
                          ? const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      '$stepNumber',
                      style: TextStyle(
                        fontFamily: 'Titan One',
                        fontSize: 13,
                        height: 1.0,
                        color: isReached ? _asanaBlue : Colors.white,
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isFinished) {
      return Scaffold(
        body: SizedBox.expand(
          child: SvgPicture.asset('assets/Pintar.svg', fit: BoxFit.fill),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFB0F9FD),
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 16),
                  decoration: const BoxDecoration(color: Color(0xFFB0F9FD)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Gempa',
                            style: TextStyle(
                              fontFamily: 'Titan One',
                              fontSize: 30,
                              color: Color(0xFF1E88E5),
                            ),
                          ),
                          Row(
                            children: List.generate(
                              _health,
                              (index) => Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: Image.asset(
                                  'assets/Health.png',
                                  width: 30,
                                  height: 30,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                        Icons.favorite,
                                        color: Colors.red,
                                        size: 30,
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildStepProgressBar(),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFF209CFF),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(36),
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Gempa sudah mereda. Tutup saklar agar tidak terjadi korsleting listrik!',
                              style: TextStyle(
                                fontFamily: 'Titan One',
                                fontSize: 18,
                                color: Colors.white,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 30),
                            Expanded(
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  GestureDetector(
                                    onTap: _onSaklarPressed,
                                    child: Transform.rotate(
                                      angle: _isSwitchOff ? 3.14159 : 0,
                                      child: Image.asset(
                                        'assets/Gempa_Game/Saklar.png',
                                        width: 72,
                                        height: 132,
                                        fit: BoxFit.contain,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const Text(
                                                  '🔌',
                                                  style: TextStyle(
                                                    fontSize: 60,
                                                  ),
                                                ),
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _onTvPressed,
                                    child: Image.asset(
                                      _isTvOn
                                          ? 'assets/Gempa_Game/TV_ON.png'
                                          : 'assets/Gempa_Game/TV_OFF.png',
                                      width: 175,
                                      height: 132,
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                              const Text(
                                                '📺',
                                                style: TextStyle(fontSize: 70),
                                              ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PauseGamePage(
                                      userLevel: widget.userLevel,
                                    ),
                                  ),
                                );
                              },
                              child: SvgPicture.asset(
                                'assets/icon/svg/HomeOn.svg',
                                width: 56,
                                height: 56,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Center(
            child: IgnorePointer(
              ignoring: !_showWrongIndicator,
              child: AnimatedOpacity(
                opacity: _showWrongIndicator ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 36,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF43B57),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Text(
                    'Kurang Tepat',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Titan One',
                      fontSize: 26,
                      color: Colors.black,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
