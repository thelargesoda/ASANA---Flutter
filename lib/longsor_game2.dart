import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'longsor_game3.dart';
import 'pause_game.dart';
import 'scoring_page.dart';

class LongsorGame2Page extends StatefulWidget {
  final int health;
  final int userLevel;

  const LongsorGame2Page({
    super.key,
    required this.health,
    required this.userLevel,
  });

  @override
  State<LongsorGame2Page> createState() => _LongsorGame2PageState();
}

class _LongsorGame2PageState extends State<LongsorGame2Page>
    with SingleTickerProviderStateMixin {
  static const int _currentQuestionStep = 2;
  static const int _totalQuestions = 5;
  static const Color _asanaBlue = Color(0xFF146399);

  late int _health;
  bool _isFinished = false;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseOpacity;

  bool _showWrongIndicator = false;
  int _wrongAttemptToken = 0;
  Timer? _wrongIndicatorTimer;

  @override
  void initState() {
    super.initState();
    _health = widget.health;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..repeat(reverse: true);
    _pulseOpacity = Tween<double>(begin: 0.25, end: 0.9).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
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

  void _handleChoice(bool isCorrect) {
    if (_isFinished) return;

    if (isCorrect) {
      _wrongIndicatorTimer?.cancel();
      setState(() {
        _showWrongIndicator = false;
        _isFinished = true;
      });

      Timer(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => LongsorGame3Page(
                health: _health,
                userLevel: widget.userLevel,
              ),
            ),
          );
        }
      });
    } else {
      setState(() {
        _health--;
      });

      if (_health <= 0) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ScoringPage(
              health: 0,
              currentLevel: widget.userLevel,
              isLongsorGame: true,
            ),
          ),
        );
      } else {
        _triggerWrongIndicator();
      }
    }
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
                            'Longsor',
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
                              'Kamu mendengar suara gemuruh keras dari atas bukit! Ke arah mana kamu harus lari?',
                              style: TextStyle(
                                fontFamily: 'Titan One',
                                fontSize: 18,
                                color: Colors.white,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final double w = constraints.maxWidth;
                                  final double h = constraints.maxHeight;

                                  return Stack(
                                    children: [
                                      Positioned.fill(
                                        child: Image.asset(
                                          'assets/Longsor_Game/Longsor_Scenario_Image.png',
                                          fit: BoxFit.fill,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  const Center(
                                                    child: Text(
                                                      '🖼️ Scenario Image',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontFamily: 'Titan One',
                                                      ),
                                                    ),
                                                  ),
                                        ),
                                      ),

                                      Positioned(
                                        left: w * 0.02,
                                        top: h * 0.44,
                                        width: w * 0.34,
                                        height: h * 0.13,
                                        child: _buildPulsingHitArea(
                                          isCorrect: true,
                                          angle: 0,
                                        ),
                                      ),

                                      Positioned(
                                        right: w * 0.02,
                                        top: h * 0.44,
                                        width: w * 0.34,
                                        height: h * 0.13,
                                        child: _buildPulsingHitArea(
                                          isCorrect: true,
                                          angle: math.pi,
                                        ),
                                      ),

                                      Positioned(
                                        left: w * 0.37,
                                        top: h * 0.58,
                                        width: w * 0.26,
                                        height: h * 0.30,
                                        child: _buildPulsingHitArea(
                                          isCorrect: false,
                                          angle: -math.pi / 2,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 12),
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

  Widget _buildPulsingHitArea({
    required bool isCorrect,
    required double angle,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _handleChoice(isCorrect),
      child: FadeTransition(
        opacity: _pulseOpacity,
        child: Container(
          color: Colors.transparent,
          alignment: Alignment.center,
          child: Transform.rotate(
            angle: angle,
            child: SvgPicture.asset(
              'assets/icon/svg/Indicator.svg',
              width: 48,
              height: 48,
              fit: BoxFit.contain,
              colorFilter: const ColorFilter.mode(
                Color(0xFFFF3B5C),
                BlendMode.srcIn,
              ),
              placeholderBuilder: (context) => const Icon(
                Icons.arrow_back_rounded,
                size: 44,
                color: Color(0xFFFF3B5C),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
