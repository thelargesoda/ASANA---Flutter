import 'package:flutter/material.dart';

import 'main_wrapper.dart';
import 'navbar.dart';

class LevelInfoPage extends StatelessWidget {
  final int userLevel;
  final String userName;

  const LevelInfoPage({super.key, this.userLevel = 1, this.userName = 'Asana'});

  static const String _banjirIconAsset = 'assets/icon/Banjir_New.png';
  static const String _longsorIconAsset = 'assets/icon/Longsor_New.png';
  static const String _kebakaranIconAsset = 'assets/icon/Kebakaran_New.png';
  static const String _gempaIconAsset = 'assets/icon/Gempa_New.png';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background & Content
          Container(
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 68),
                    const Spacer(),

                    // Level 1 & Level 2 Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildLevelCard(
                          levelNumber: 1,
                          iconAsset: _banjirIconAsset,
                          fallbackEmoji: '🌊',
                          isUnlocked: userLevel >= 1,
                        ),
                        _buildLevelCard(
                          levelNumber: 2,
                          iconAsset: _longsorIconAsset,
                          fallbackEmoji: '⛰️',
                          isUnlocked: userLevel >= 2,
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Level 3 & Level 4 Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildLevelCard(
                          levelNumber: 3,
                          iconAsset: _kebakaranIconAsset,
                          fallbackEmoji: '🔥',
                          isUnlocked: userLevel >= 3,
                        ),
                        _buildLevelCard(
                          levelNumber: 4,
                          iconAsset: _gempaIconAsset,
                          fallbackEmoji: '🏚️',
                          isUnlocked: userLevel >= 4,
                        ),
                      ],
                    ),

                    const Spacer(),

                    // "KEMBALI" BUTTON
                    Transform.translate(
                      offset: const Offset(0, -10),
                      child: SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: Container(
                          decoration: BoxDecoration(
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                              } else {
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const MainWrapper(),
                                  ),
                                  (route) => false,
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFADA32),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(32),
                                side: const BorderSide(
                                  color: Colors.white,
                                  width: 3.5,
                                ),
                              ),
                            ),
                            child: const Text(
                              'Kembali',
                              style: TextStyle(
                                fontFamily: 'Titan One',
                                fontSize: 26,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 90),
                  ],
                ),
              ),
            ),
          ),

          // Persistent Top Navbar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CustomTopNavBar(userLevel: userLevel, userName: userName),
          ),

          // Persistent Bottom Navbar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomBottomNavBar(
              activeIndex: -1,
              onTabSelected: (index) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MainWrapper(
                      userName: userName,
                      userLevel: userLevel,
                      initialIndex: index,
                    ),
                  ),
                  (route) => false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCard({
    required int levelNumber,
    required String iconAsset,
    required String fallbackEmoji,
    required bool isUnlocked,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 148,
          height: 148,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isUnlocked
                ? const Color(0xFFB0F9FD)
                : const Color(0xFFD9D9D9),
            borderRadius: BorderRadius.circular(36),
            border: Border.all(color: const Color(0xFF1988D9), width: 3.5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 6),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Image.asset(
            iconAsset,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            errorBuilder: (context, error, stackTrace) =>
                Text(fallbackEmoji, style: const TextStyle(fontSize: 66)),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'level $levelNumber',
          style: const TextStyle(
            fontFamily: 'Titan One',
            fontSize: 26,
            color: Colors.white,
            shadows: [
              Shadow(
                color: Colors.black38,
                offset: Offset(0, 3),
                blurRadius: 5,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
