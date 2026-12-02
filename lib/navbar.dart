import 'dart:async';
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'level_info.dart';
import 'main.dart';

// Shared helper so every navbar tap plays ButtonSound.mp3 cleanly
final AudioPlayer _navButtonAudioPlayer = AudioPlayer();

void _playButtonSound() {
  unawaited(() async {
    try {
      await _navButtonAudioPlayer.stop();
      await _navButtonAudioPlayer.play(AssetSource('Audio/ButtonSound.mp3'));
    } catch (_) {}
  }());
}

// =============================================================================
// FIXED TOP NAVBAR
// =============================================================================
class CustomTopNavBar extends StatelessWidget {
  final int userLevel;
  final String userName;

  const CustomTopNavBar({
    super.key,
    this.userLevel = 1,
    this.userName = 'Asana',
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Align(
          alignment: Alignment.topCenter,
          child: FractionallySizedBox(
            widthFactor: 0.70,
            child: Container(
              height: 58,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFB0F9FD),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white, width: 3.0),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // --- LEFT SIDE: Avatar with Logout Popup + Username ---
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PopupMenuButton<String>(
                        offset: const Offset(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(color: Colors.white, width: 3),
                        ),
                        color: const Color(0xFFB0F9FD),
                        elevation: 8,
                        onOpened: _playButtonSound,
                        onSelected: (value) {
                          _playButtonSound();
                          if (value == 'logout') {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const WelcomePage(),
                              ),
                              (route) => false,
                            );
                          }
                        },
                        itemBuilder: (BuildContext context) => [
                          const PopupMenuItem<String>(
                            value: 'logout',
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.logout_rounded,
                                  color: Colors.redAccent,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Keluar Akun',
                                  style: TextStyle(
                                    fontFamily: 'Titan One',
                                    fontSize: 15,
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            '🐼',
                            style: TextStyle(fontSize: 25),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Username Text
                      Text(
                        userName,
                        style: const TextStyle(
                          fontFamily: 'Titan One',
                          fontSize: 20,
                          color: Color(0xFF1E88E5),
                        ),
                      ),
                    ],
                  ),

                  // --- RIGHT SIDE: Level Badge ---
                  GestureDetector(
                    onTap: () {
                      _playButtonSound();
                      if (context
                              .findAncestorWidgetOfExactType<LevelInfoPage>() !=
                          null) {
                        return;
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LevelInfoPage(
                            userLevel: userLevel,
                            userName: userName,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFADA32),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Text(
                        'Level $userLevel',
                        style: const TextStyle(
                          fontFamily: 'Titan One',
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// FIXED BOTTOM NAVBAR
// =============================================================================
class CustomBottomNavBar extends StatelessWidget {
  final int activeIndex;
  final ValueChanged<int> onTabSelected;

  const CustomBottomNavBar({
    super.key,
    required this.activeIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFB0F9FD),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: Color(0xFF1988D9), width: 3.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, -3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SafeArea(
        top: false,
        bottom: true,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildNavItem(
              index: 0,
              activeSvg: 'assets/icon/svg/HomeOn.svg',
              inactiveSvg: 'assets/icon/svg/HomeOff.svg',
            ),
            const SizedBox(width: 54),
            _buildNavItem(
              index: 1,
              activeSvg: 'assets/icon/svg/MateriOn.svg',
              inactiveSvg: 'assets/icon/svg/MateriOff.svg',
            ),
            const SizedBox(width: 54),
            _buildNavItem(
              index: 2,
              activeSvg: 'assets/icon/svg/StarOn.svg',
              inactiveSvg: 'assets/icon/svg/StarOff.svg',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String activeSvg,
    required String inactiveSvg,
  }) {
    final bool isActive = activeIndex == index;
    final String svgAsset = isActive ? activeSvg : inactiveSvg;
    const double iconSize = 60;

    return GestureDetector(
      onTap: () {
        _playButtonSound();
        if (!isActive) {
          onTabSelected(index);
        }
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: isActive ? 1.12 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: const Offset(0, 3.5),
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 2.2, sigmaY: 2.2),
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: isActive ? 0.34 : 0.24),
                    BlendMode.srcIn,
                  ),
                  child: SvgPicture.asset(
                    svgAsset,
                    width: iconSize,
                    height: iconSize,
                  ),
                ),
              ),
            ),
            SvgPicture.asset(
              svgAsset,
              width: iconSize,
              height: iconSize,
              placeholderBuilder: (context) => Icon(
                isActive ? Icons.stars : Icons.stars_outlined,
                size: isActive ? 44 : 38,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
