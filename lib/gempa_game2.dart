import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'gempa_game3.dart';
import 'pause_game.dart';
import 'scoring_page.dart';

class GempaGame2Page extends StatefulWidget {
  final int health;
  final int userLevel;

  const GempaGame2Page({
    super.key,
    required this.health,
    required this.userLevel,
  });

  @override
  State<GempaGame2Page> createState() => _GempaGame2PageState();
}

class _GempaGame2PageState extends State<GempaGame2Page> {
  static const int _currentQuestionStep = 2;
  static const int _totalQuestions = 5;
  static const Color _asanaBlue = Color(0xFF146399);

  late int _health;
  bool _isFinished = false;

  bool _showWrongIndicator = false;
  int _wrongAttemptToken = 0;
  Timer? _wrongIndicatorTimer;

  final Map<String, bool> _vasePlaced = {
    'yellow': false,
    'blue': false,
    'pink': false,
  };

  @override
  void initState() {
    super.initState();
    _health = widget.health;
  }

  @override
  void dispose() {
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

  void _onVaseDropped(String vaseKey) {
    if (_isFinished || _vasePlaced[vaseKey] == true) return;

    setState(() {
      _vasePlaced[vaseKey] = true;
    });

    if (_vasePlaced.values.every((placed) => placed)) {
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
              builder: (context) =>
                  GempaGame3Page(health: _health, userLevel: widget.userLevel),
            ),
          );
        }
      });
    }
  }

  void _onWrongDrop() {
    if (_isFinished) return;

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
            isGempaGame: true,
          ),
        ),
      );
    } else {
      _triggerWrongIndicator();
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
                    child: Column(
                      children: [
                        const Padding(
                          padding: EdgeInsets.fromLTRB(22, 24, 22, 14),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Gempa akan datang! Seret vas bunga kaca menjauh dari tepi meja ke lantai yang aman.',
                              style: TextStyle(
                                fontFamily: 'Titan One',
                                fontSize: 18,
                                color: Colors.white,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final double playWidth = constraints.maxWidth;
                              final double playHeight = constraints.maxHeight;

                              return Stack(
                                children: [
                                  Positioned.fill(
                                    child: DragTarget<String>(
                                      onAcceptWithDetails: (_) =>
                                          _onWrongDrop(),
                                      builder: (context, _, _) => Image.asset(
                                        'assets/Gempa_Game/Environtment_1.png',
                                        fit: BoxFit.fill,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                Container(
                                                  color: const Color(
                                                    0xFFC7DAE2,
                                                  ),
                                                ),
                                      ),
                                    ),
                                  ),

                                  Positioned(
                                    left: playWidth * 0.06,
                                    bottom: playHeight * 0.14,
                                    width: playWidth * 0.56,
                                    height: playHeight * 0.30,
                                    child: DragTarget<String>(
                                      onAcceptWithDetails: (details) =>
                                          _onVaseDropped(details.data),
                                      builder:
                                          (
                                            context,
                                            candidateData,
                                            rejectedData,
                                          ) {
                                            return Container(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(22),
                                                border: Border.all(
                                                  color: const Color(0xFFF43B57)
                                                      .withValues(alpha: 0.75),
                                                  width: 2.5,
                                                ),
                                                color: candidateData.isNotEmpty
                                                    ? Colors.white.withValues(
                                                        alpha: 0.18,
                                                      )
                                                    : Colors.transparent,
                                              ),
                                              child: Wrap(
                                                spacing: 10,
                                                alignment: WrapAlignment.center,
                                                runAlignment:
                                                    WrapAlignment.center,
                                                children: [
                                                  if (_vasePlaced['yellow']!)
                                                    Image.asset(
                                                      'assets/Gempa_Game/Yellow_Vase.png',
                                                      width: 45,
                                                      height: 45,
                                                    ),
                                                  if (_vasePlaced['blue']!)
                                                    Image.asset(
                                                      'assets/Gempa_Game/Blue_Vase.png',
                                                      width: 45,
                                                      height: 45,
                                                    ),
                                                  if (_vasePlaced['pink']!)
                                                    Image.asset(
                                                      'assets/Gempa_Game/Pink_Vase.png',
                                                      width: 45,
                                                      height: 45,
                                                    ),
                                                ],
                                              ),
                                            );
                                          },
                                    ),
                                  ),

                                  if (!_vasePlaced['yellow']!)
                                    Positioned(
                                      left: playWidth * 0.15,
                                      top: playHeight * 0.33,
                                      child: Draggable<String>(
                                        data: 'yellow',
                                        feedback: Image.asset(
                                          'assets/Gempa_Game/Yellow_Vase.png',
                                          width: 55,
                                          height: 55,
                                        ),
                                        childWhenDragging:
                                            const SizedBox.shrink(),
                                        child: Image.asset(
                                          'assets/Gempa_Game/Yellow_Vase.png',
                                          width: 50,
                                          height: 50,
                                        ),
                                      ),
                                    ),

                                  if (!_vasePlaced['blue']!)
                                    Positioned(
                                      right: playWidth * 0.22,
                                      top: playHeight * 0.22,
                                      child: Draggable<String>(
                                        data: 'blue',
                                        feedback: Image.asset(
                                          'assets/Gempa_Game/Blue_Vase.png',
                                          width: 50,
                                          height: 50,
                                        ),
                                        childWhenDragging:
                                            const SizedBox.shrink(),
                                        child: Image.asset(
                                          'assets/Gempa_Game/Blue_Vase.png',
                                          width: 45,
                                          height: 45,
                                        ),
                                      ),
                                    ),

                                  if (!_vasePlaced['pink']!)
                                    Positioned(
                                      right: playWidth * 0.10,
                                      top: playHeight * 0.25,
                                      child: Draggable<String>(
                                        data: 'pink',
                                        feedback: Image.asset(
                                          'assets/Gempa_Game/Pink_Vase.png',
                                          width: 50,
                                          height: 50,
                                        ),
                                        childWhenDragging:
                                            const SizedBox.shrink(),
                                        child: Image.asset(
                                          'assets/Gempa_Game/Pink_Vase.png',
                                          width: 45,
                                          height: 45,
                                        ),
                                      ),
                                    ),

                                  Positioned(
                                    left: 22,
                                    bottom: 18,
                                    child: SafeArea(
                                      top: false,
                                      child: GestureDetector(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  PauseGamePage(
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
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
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
