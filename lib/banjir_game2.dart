import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'banjir_game3.dart';
import 'pause_game.dart';
import 'scoring_page.dart';

class BanjirGame2Page extends StatefulWidget {
  final int health;
  final int userLevel;

  const BanjirGame2Page({super.key, required this.health, this.userLevel = 1});

  @override
  State<BanjirGame2Page> createState() => _BanjirGame2PageState();
}

class _BanjirGame2PageState extends State<BanjirGame2Page> {
  static const int _currentQuestionStep = 2;
  static const int _totalQuestions = 5;
  static const Color _asanaBlue = Color(0xFF146399);
  static const Color _optionCyan = Color(0xFFB0F9FD);

  late int _health;
  bool _isFinished = false;

  bool _showWrongIndicator = false;
  int _wrongAttemptToken = 0;
  Timer? _wrongIndicatorTimer;

  final List<String> _actions = [
    'Berjalan mengungsi ke tempat tinggi/posko.',
    'Mematikan aliran listrik.',
    'Mengambil Tas Siaga.',
  ];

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

  void _submitAnswer() {
    bool isCorrect =
        _actions[0] == 'Mengambil Tas Siaga.' &&
        _actions[1] == 'Mematikan aliran listrik.' &&
        _actions[2] == 'Berjalan mengungsi ke tempat tinggi/posko.';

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
              builder: (context) =>
                  BanjirGame3Page(health: _health, userLevel: widget.userLevel),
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
              isBanjirGame: true,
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

  Widget _buildOptionPill({
    required int index,
    required String text,
    bool isDragging = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: _optionCyan,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDragging ? 0.28 : 0.16),
            blurRadius: isDragging ? 10 : 6,
            offset: Offset(0, isDragging ? 5 : 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}.',
              style: const TextStyle(
                fontFamily: 'Titan One',
                fontSize: 15,
                height: 1.0,
                color: _asanaBlue,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Titan One',
                fontSize: 13.5,
                color: _asanaBlue,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.drag_indicator_rounded, color: _asanaBlue, size: 20),
        ],
      ),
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
                // Top Header Bar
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
                            'Banjir',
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

                // Main Blue Rounded Sheet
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
                              'Susun urutan tindakan yang benar saat air mulai masuk ke rumah!',
                              style: TextStyle(
                                fontFamily: 'Titan One',
                                fontSize: 22,
                                color: Colors.white,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Borderless full-surface draggable option pills
                            Expanded(
                              child: ReorderableListView.builder(
                                buildDefaultDragHandles: false,
                                itemCount: _actions.length,
                                proxyDecorator: (child, index, animation) {
                                  return Material(
                                    color: Colors.transparent,
                                    elevation: 0,
                                    child: ScaleTransition(
                                      scale: Tween<double>(
                                        begin: 1.0,
                                        end: 1.03,
                                      ).animate(animation),
                                      child: _buildOptionPill(
                                        index: index,
                                        text: _actions[index],
                                        isDragging: true,
                                      ),
                                    ),
                                  );
                                },
                                onReorder: (oldIndex, newIndex) {
                                  setState(() {
                                    if (newIndex > oldIndex) newIndex -= 1;
                                    final item = _actions.removeAt(oldIndex);
                                    _actions.insert(newIndex, item);
                                  });
                                },
                                itemBuilder: (context, index) {
                                  final String actionText = _actions[index];
                                  return Padding(
                                    key: ValueKey(actionText),
                                    padding: const EdgeInsets.only(bottom: 18),
                                    child: ReorderableDragStartListener(
                                      index: index,
                                      child: _buildOptionPill(
                                        index: index,
                                        text: actionText,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Bottom Home Icon + Selesai Button
                            Row(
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
                                const SizedBox(width: 14),
                                Expanded(
                                  child: SizedBox(
                                    height: 56,
                                    child: ElevatedButton(
                                      onPressed: _submitAnswer,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFFFADA32,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            28,
                                          ),
                                          side: const BorderSide(
                                            color: Colors.white,
                                            width: 3.5,
                                          ),
                                        ),
                                        elevation: 4,
                                      ),
                                      child: const Text(
                                        'Selesai',
                                        style: TextStyle(
                                          fontFamily: 'Titan One',
                                          fontSize: 22,
                                          color: _asanaBlue,
                                        ),
                                      ),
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
