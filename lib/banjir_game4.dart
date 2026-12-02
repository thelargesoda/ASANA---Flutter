import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'banjir_game5.dart';
import 'pause_game.dart';

class BanjirGame4Page extends StatefulWidget {
  final int health;
  final int userLevel;

  const BanjirGame4Page({super.key, required this.health, this.userLevel = 1});

  @override
  State<BanjirGame4Page> createState() => _BanjirGame4PageState();
}

class _BanjirGame4PageState extends State<BanjirGame4Page> {
  static const String _targetWord = 'DRAINASE';
  static const String _clueText =
      'Saluran pembuangan air yang tersumbat dapat memicu banjir disebut?';

  late int _health;
  late List<String?> _placedLetters;
  late List<int?> _placedTileIndices;
  late List<String> _availableTiles;
  late List<bool> _tileUsed;

  bool _isFinished = false;
  bool _isWrongAttempt = false;

  bool _showWrongIndicator = false;
  int _wrongAttemptToken = 0;
  Timer? _wrongIndicatorTimer;

  @override
  void initState() {
    super.initState();
    _health = widget.health;
    _availableTiles = ['A', 'D', 'E', 'I', 'N', 'R', 'S', 'A'];
    _resetBoard();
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

  void _resetBoard() {
    final int len = _targetWord.length;
    _placedLetters = List.filled(len, null);
    _placedTileIndices = List.filled(len, null);
    _tileUsed = List.filled(_availableTiles.length, false);
    _isWrongAttempt = false;
  }

  void _onTileTap(int tileIndex) {
    if (_tileUsed[tileIndex] || _isFinished) return;

    int emptySlot = _placedLetters.indexOf(null);
    if (emptySlot != -1) {
      setState(() {
        _isWrongAttempt = false;
        _placedLetters[emptySlot] = _availableTiles[tileIndex];
        _placedTileIndices[emptySlot] = tileIndex;
        _tileUsed[tileIndex] = true;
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
                  builder: (context) => BanjirGame5Page(
                    health: _health,
                    userLevel: widget.userLevel,
                  ),
                ),
              );
            }
          });
        } else {
          setState(() {
            _isWrongAttempt = true;
            if (_health > 1) {
              _health--;
            }
          });
          _triggerWrongIndicator();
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
      _resetBoard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final int wordLength = _targetWord.length;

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
                        'Soal – 4',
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
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          _clueText,
                          style: TextStyle(
                            fontFamily: 'Titan One',
                            fontSize: 21,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 36),
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 6,
                            runSpacing: 10,
                            children: List.generate(wordLength, (index) {
                              final Color borderColor = _isWrongAttempt
                                  ? const Color(0xFFFF6B6B)
                                  : Colors.white;
                              return GestureDetector(
                                onTap: () => _onSlotTap(index),
                                child: Container(
                                  width: 36,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: borderColor,
                                        width: 4,
                                      ),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    _placedLetters[index] ?? '',
                                    style: TextStyle(
                                      fontFamily: 'Titan One',
                                      fontSize: 26,
                                      color: _isWrongAttempt
                                          ? const Color(0xFFFFD166)
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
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
                        const SizedBox(height: 42),
                        Center(
                          child: Wrap(
                            spacing: 16,
                            runSpacing: 16,
                            alignment: WrapAlignment.center,
                            children: List.generate(_availableTiles.length, (
                              index,
                            ) {
                              if (_tileUsed[index]) {
                                return const SizedBox(width: 48, height: 48);
                              }
                              return GestureDetector(
                                onTap: () => _onTileTap(index),
                                child: Text(
                                  _availableTiles[index],
                                  style: const TextStyle(
                                    fontFamily: 'Titan One',
                                    fontSize: 42,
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
}
