import 'package:flutter/material.dart';

import 'banjir_materi.dart';
import 'gempa_materi.dart';
import 'kebakaran_materi.dart';
import 'longsor_materi.dart';

class MateriOptionPage extends StatefulWidget {
  final int userLevel;
  final String userName;

  const MateriOptionPage({
    super.key,
    this.userLevel = 1,
    this.userName = 'Asana',
  });

  @override
  State<MateriOptionPage> createState() => _MateriOptionPageState();
}

class _MateriOptionPageState extends State<MateriOptionPage> {
  int _currentIndex = 0;
  late PageController _pageController;

  final List<Map<String, dynamic>> _materiItems = [
    {
      'title': 'Banjir',
      'assetPath': 'assets/icon/Banjir_New.png',
      'iconSize': 205.0,
      'gapAfterIcon': 10.0,
      'requiredLevel': 1,
    },
    {
      'title': 'Longsor',
      'assetPath': 'assets/icon/Longsor_New.png',
      'iconSize': 205.0,
      'gapAfterIcon': 10.0,
      'requiredLevel': 2,
    },
    {
      'title': 'Kebakaran',
      'assetPath': 'assets/icon/Kebakaran_New.png',
      'iconSize': 205.0,
      'gapAfterIcon': 10.0,
      'requiredLevel': 3,
    },
    {
      'title': 'Gempa Bumi',
      'assetPath': 'assets/icon/Gempa_New.png',
      'iconSize': 205.0,
      'gapAfterIcon': 10.0,
      'requiredLevel': 4,
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0, viewportFraction: 0.72);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToSelectedMateri() {
    Widget targetPage;

    switch (_currentIndex) {
      case 0:
        targetPage = BanjirMateriPage(
          userLevel: widget.userLevel,
          userName: widget.userName,
        );
        break;
      case 1:
        targetPage = LongsorMateriPage(
          userLevel: widget.userLevel,
          userName: widget.userName,
        );
        break;
      case 2:
        targetPage = KebakaranMateriPage(
          userLevel: widget.userLevel,
          userName: widget.userName,
        );
        break;
      case 3:
        targetPage = GempaMateriPage(
          userLevel: widget.userLevel,
          userName: widget.userName,
        );
        break;
      default:
        return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => targetPage),
    );
  }

  Widget _buildCardIcon(Map<String, dynamic> item, bool cardUnlocked) {
    if (!cardUnlocked) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Image.asset(
          'assets/icon/Lock.png',
          width: 170,
          height: 170,
          fit: BoxFit.contain,
        ),
      );
    }

    final String assetPath = item['assetPath'] as String;
    final double iconSize = (item['iconSize'] as double?) ?? 205.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Image.asset(
        assetPath,
        width: iconSize,
        height: iconSize,
        fit: BoxFit.contain,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int requiredLevel =
        _materiItems[_currentIndex]['requiredLevel'] as int;
    final bool isUnlocked = widget.userLevel >= requiredLevel;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/Main_Background2.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 90),
          child: Column(
            children: [
              const SizedBox(height: 5),

              // Horizontal Card Slider with Figma scaling effect for unchosen items
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _materiItems.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final item = _materiItems[index];
                    final int cardReqLevel = item['requiredLevel'] as int;
                    final bool cardUnlocked = widget.userLevel >= cardReqLevel;
                    final double gapAfterIcon =
                        (item['gapAfterIcon'] as double?) ?? 10.0;

                    return AnimatedBuilder(
                      animation: _pageController,
                      builder: (context, child) {
                        double value = 1.0;
                        if (_pageController.position.haveDimensions) {
                          value = _pageController.page! - index;
                          value = (1 - (value.abs() * 0.25)).clamp(0.65, 1.0);
                        } else {
                          value = (index == _currentIndex) ? 1.0 : 0.65;
                        }
                        return Center(
                          child: Transform.scale(scale: value, child: child),
                        );
                      },
                      child: SizedBox(
                        height: 390,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFB0F9FD),
                              borderRadius: BorderRadius.circular(32),
                              border: Border.all(
                                color: const Color(0xFF1988D9),
                                width: 4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.7),
                                  blurRadius: 12,
                                  spreadRadius: 0,
                                  offset: const Offset(0, 15),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // New custom icon for each materi, or lock if locked
                                _buildCardIcon(item, cardUnlocked),
                                SizedBox(height: gapAfterIcon),
                                // Title Text
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    item['title'] as String,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Titan One',
                                      fontSize: 28,
                                      color: cardUnlocked
                                          ? const Color(0xFF1E88E5)
                                          : Colors.grey[600],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // White level indicator shown ONLY when the active item is locked
              if (!isUnlocked) ...[
                Transform.translate(
                  offset: const Offset(
                    0,
                    -70,
                  ), // Negative = UP, Positive = DOWN
                  child: Text(
                    'Level $requiredLevel',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Titan One',
                      fontSize: 32,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          offset: Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ] else
                const SizedBox(height: 50),

              // PUT METHOD 2 HERE: Wrap your button's Padding in Transform.translate
              Transform.translate(
                offset: const Offset(0, -25),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      onPressed: isUnlocked ? _navigateToSelectedMateri : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFADA32),
                        disabledBackgroundColor: const Color(0xFFD9D9D9),
                        elevation: isUnlocked ? 6 : 0,
                        shadowColor: Colors.black45,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                          side: const BorderSide(color: Colors.white, width: 4),
                        ),
                      ),
                      child: Text(
                        'Lanjutkan',
                        style: TextStyle(
                          fontFamily: 'Titan One',
                          fontSize: 26,
                          color: isUnlocked
                              ? const Color(0xFF146399)
                              : const Color(0xFF146399),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
