import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'banjir_game2.dart';
import 'pause_game.dart';
import 'scoring_page.dart';

enum _TrashCategory { b3, anorganik, organik }

class _TrashItemData {
  final String assetPath;
  final _TrashCategory category;
  final Offset relativePos;
  final double size;

  const _TrashItemData({
    required this.assetPath,
    required this.category,
    required this.relativePos,
    required this.size,
  });
}

class BanjirGamePage extends StatefulWidget {
  final int initialHealth;
  final int userLevel;

  const BanjirGamePage({super.key, this.initialHealth = 3, this.userLevel = 1});

  @override
  State<BanjirGamePage> createState() => _BanjirGamePageState();
}

class _BanjirGamePageState extends State<BanjirGamePage> {
  late int _health;
  late List<bool> _trashVisible;
  late int _remainingTrash;
  bool _isFinished = false;

  bool _showWrongIndicator = false;
  int _wrongAttemptToken = 0;
  Timer? _wrongIndicatorTimer;

  static const List<_TrashItemData> _trashItems = [
    _TrashItemData(
      assetPath: 'assets/Kaleng.png',
      category: _TrashCategory.b3,
      relativePos: Offset(0.18, 0.25),
      size: 68,
    ),
    _TrashItemData(
      assetPath: 'assets/Botol.png',
      category: _TrashCategory.anorganik,
      relativePos: Offset(0.42, 0.14),
      size: 76,
    ),
    _TrashItemData(
      assetPath: 'assets/Trashed_Apple.png',
      category: _TrashCategory.organik,
      relativePos: Offset(0.66, 0.24),
      size: 68,
    ),
    _TrashItemData(
      assetPath: 'assets/Plastik.png',
      category: _TrashCategory.anorganik,
      relativePos: Offset(0.26, 0.41),
      size: 76,
    ),
    _TrashItemData(
      assetPath: 'assets/Kaleng2.png',
      category: _TrashCategory.b3,
      relativePos: Offset(0.58, 0.43),
      size: 72,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _health = widget.initialHealth;
    _trashVisible = List.filled(_trashItems.length, true);
    _remainingTrash = _trashItems.length;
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

  void _onTrashDropped(int trashIndex, _TrashCategory targetBin) {
    if (_isFinished || !_trashVisible[trashIndex]) return;

    final item = _trashItems[trashIndex];
    if (item.category == targetBin) {
      setState(() {
        _trashVisible[trashIndex] = false;
        _remainingTrash--;
      });

      if (_remainingTrash == 0) {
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
                builder: (context) => BanjirGame2Page(
                  health: _health,
                  userLevel: widget.userLevel,
                ),
              ),
            );
          }
        });
      }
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

  @override
  Widget build(BuildContext context) {
    if (_isFinished) {
      return Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/Background_Sub.png'),
              fit: BoxFit.fill,
            ),
          ),
          child: const Align(
            alignment: Alignment(0.0, -0.14),
            child: Text(
              'GOOD\nJOB!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Titan One',
                fontSize: 52,
                height: 1.15,
                color: Colors.white,
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1E88E5),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFFB0F9FD),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Soal – 1',
                        style: TextStyle(
                          fontFamily: 'Titan One',
                          fontSize: 28,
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
                              width: 32,
                              height: 32,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double playWidth = constraints.maxWidth;
                      final double playHeight = constraints.maxHeight;

                      return Stack(
                        children: [
                          const Positioned(
                            top: 20,
                            left: 20,
                            right: 20,
                            child: Text(
                              'Masukkan sampah ke\ntempat yang seharusnya!',
                              style: TextStyle(
                                fontFamily: 'Titan One',
                                fontSize: 22,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                          ),
                          for (int i = 0; i < _trashItems.length; i++)
                            if (_trashVisible[i])
                              Positioned(
                                left: _trashItems[i].relativePos.dx * playWidth,
                                top: _trashItems[i].relativePos.dy * playHeight,
                                child: Draggable<int>(
                                  data: i,
                                  feedback: Image.asset(
                                    _trashItems[i].assetPath,
                                    width: _trashItems[i].size + 8,
                                    height: _trashItems[i].size + 8,
                                    fit: BoxFit.contain,
                                  ),
                                  childWhenDragging: const SizedBox.shrink(),
                                  child: Image.asset(
                                    _trashItems[i].assetPath,
                                    width: _trashItems[i].size,
                                    height: _trashItems[i].size,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 86,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFB0F9FD),
                                borderRadius: BorderRadius.circular(36),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _buildBinTarget(
                                    category: _TrashCategory.b3,
                                    assetPath: 'assets/Banjir_Game/B3.png',
                                  ),
                                  _buildBinTarget(
                                    category: _TrashCategory.anorganik,
                                    assetPath:
                                        'assets/Banjir_Game/Anorganik.png',
                                  ),
                                  _buildBinTarget(
                                    category: _TrashCategory.organik,
                                    assetPath: 'assets/Banjir_Game/Organik.png',
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 20,
                            bottom: 16,
                            child: GestureDetector(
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
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Centered "Kurang Tepat" badge with opacity fade transition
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

  Widget _buildBinTarget({
    required _TrashCategory category,
    required String assetPath,
  }) {
    return DragTarget<int>(
      onAcceptWithDetails: (details) => _onTrashDropped(details.data, category),
      builder: (context, candidateData, rejectedData) {
        final bool isHovered = candidateData.isNotEmpty;
        return AnimatedScale(
          scale: isHovered ? 1.08 : 1.0,
          duration: const Duration(milliseconds: 140),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isHovered ? Colors.white : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: Image.asset(
              assetPath,
              width: 88,
              height: 118,
              fit: BoxFit.contain,
            ),
          ),
        );
      },
    );
  }
}
