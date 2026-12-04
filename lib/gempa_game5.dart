import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'pause_game.dart';
import 'scoring_page.dart';

class GempaGame5Page extends StatefulWidget {
  final int health;
  final int userLevel;

  const GempaGame5Page({
    super.key,
    required this.health,
    required this.userLevel,
  });

  @override
  State<GempaGame5Page> createState() => _GempaGame5PageState();
}

class _GempaGame5PageState extends State<GempaGame5Page> {
  static const int _currentQuestionStep = 5;
  static const int _totalQuestions = 5;
  static const Color _asanaBlue = Color(0xFF146399);
  static const String _targetWord = 'BERLINDUNG';

  late int _health;
  final List<String?> _placedLetters = List.filled(10, null);
  final List<int?> _placedTileIndices = List.filled(10, null);
  final List<String> _availableTiles = [
    'R',
    'D',
    'N',
    'L',
    'B',
    'U',
    'G',
    'I',
    'N',
    'E',
  ];
  final List<bool> _tileUsed = List.filled(10, false);

  bool _isFinished = false;
  bool _isWrongAttempt = false;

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

  void _onTileTap(int index) {
    if (_tileUsed[index] || _isFinished) return;

    int emptySlot = _placedLetters.indexOf(null);
    if (emptySlot != -1) {
      setState(() {
        _isWrongAttempt = false;
        _placedLetters[emptySlot] = _availableTiles[index];
        _placedTileIndices[emptySlot] = index;
        _tileUsed[index] = true;
      });

      if (!_placedLetters.contains(null)) {
        String currentWord = _placedLetters.join();
        if (currentWord == _targetWord) {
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
                  builder: (context) => ScoringPage(
                    health: _health,
                    currentLevel: widget.userLevel,
                    isGempaGame: true,
                  ),
                ),
              );
            }
          });
        } else {
          setState(() {
            _isWrongAttempt = true;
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
      }
    }
  }

  void _onSlotTap(int slotIndex) {
    if (_isFinished) return;
    final int? usedTileIndex = _placedTileIndices[slotIndex];
    if (usedTileIndex != null) {
      setState(() {
        _isWrongAttempt = false;
        _placedLetters[slotIndex] = null;
        _placedTileIndices[slotIndex] = null;
        _tileUsed[usedTileIndex] = false;
      });
    }
  }

  void _resetWord() {
    setState(() {
      _isWrongAttempt = false;
      _placedLetters.fillRange(0, 10, null);
      _placedTileIndices.fillRange(0, 10, null);
      _tileUsed.fillRange(0, 10, false);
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
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Susun huruf acak ini menjadi tindakan yang harus dilakukan ketika terjadi gempa!',
                              style: TextStyle(
                                fontFamily: 'Titan One',
                                fontSize: 18,
                                color: Colors.white,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 32),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(10, (index) {
                                final Color borderColor = _isWrongAttempt
                                    ? const Color(0xFFFF6B6B)
                                    : Colors.white;
                                return GestureDetector(
                                  onTap: () => _onSlotTap(index),
                                  child: Container(
                                    width: 26,
                                    height: 40,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: borderColor,
                                          width: 3.5,
                                        ),
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      _placedLetters[index] ?? '',
                                      style: TextStyle(
                                        fontFamily: 'Titan One',
                                        fontSize: 18,
                                        color: _isWrongAttempt
                                            ? const Color(0xFFFFD166)
                                            : Colors.white,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                            if (_isWrongAttempt) ...[
                              const SizedBox(height: 12),
                              const Center(
                                child: Text(
                                  'Belum tepat! Ketuk huruf atau tekan Ulangi',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Titan One',
                                    fontSize: 14,
                                    color: Color(0xFFFFD166),
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 40),
                            Center(
                              child: Wrap(
                                spacing: 18,
                                runSpacing: 16,
                                alignment: WrapAlignment.center,
                                children: List.generate(10, (index) {
                                  if (_tileUsed[index]) {
                                    return const SizedBox(
                                      width: 35,
                                      height: 35,
                                    );
                                  }
                                  return GestureDetector(
                                    onTap: () => _onTileTap(index),
                                    child: Text(
                                      _availableTiles[index],
                                      style: const TextStyle(
                                        fontFamily: 'Titan One',
                                        fontSize: 34,
                                        color: Colors.white,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black38,
                                            offset: Offset(0, 3),
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                            const Spacer(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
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
                                TextButton(
                                  onPressed: _resetWord,
                                  child: const Text(
                                    'Ulangi',
                                    style: TextStyle(
                                      fontFamily: 'Titan One',
                                      fontSize: 18,
                                      color: Color(0xFFFADA32),
                                    ),
                                  ),
                                ),
                              ],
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
