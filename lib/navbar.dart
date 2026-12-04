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
  final String? userGender;

  static const Color _asanaBlue = Color(0xFF146399);
  static const String _manPngAsset = 'assets/Man.png';
  static const String _womanPngAsset = 'assets/Woman.png';

  const CustomTopNavBar({
    super.key,
    this.userLevel = 1,
    this.userName = 'Asana',
    this.userGender,
  });

  String? _resolveGenderAvatarAsset() {
    final String normalized = (userGender ?? '').trim().toLowerCase();
    if (normalized == 'laki-laki' ||
        normalized == 'laki laki' ||
        normalized == 'male' ||
        normalized == 'man' ||
        normalized == 'guy' ||
        normalized == 'l') {
      return _manPngAsset;
    }
    if (normalized == 'perempuan' ||
        normalized == 'female' ||
        normalized == 'woman' ||
        normalized == 'girl' ||
        normalized == 'p') {
      return _womanPngAsset;
    }
    return null;
  }

  Widget _buildAvatarWidget() {
    final String? genderAsset = _resolveGenderAvatarAsset();

    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      child: genderAsset != null
          ? Image.asset(
              genderAsset,
              width: 36,
              height: 36,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Text('🐼', style: TextStyle(fontSize: 25)),
            )
          : const Text('🐼', style: TextStyle(fontSize: 25)),
    );
  }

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
                        child: _buildAvatarWidget(),
                      ),
                      const SizedBox(width: 8),

                      // Username Text
                      Text(
                        userName,
                        style: const TextStyle(
                          fontFamily: 'Titan One',
                          fontSize: 16,
                          color: _asanaBlue,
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
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFADA32),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Text(
                        'Level $userLevel',
                        style: const TextStyle(
                          fontFamily: 'Titan One',
                          fontSize: 14,
                          color: _asanaBlue,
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

  // --- ADJUST NAVBAR CONTAINER FIT HERE ---
  static const double _containerHeight =
      132; // Overall height of bottom bar area
  static const double _containerScale = 1.1; // > 1.0 bigger, < 1.0 smaller
  static const double _containerOffsetX = 0.0; // - left, + right
  static const double _containerOffsetY = 15.5; // - up, + down

  // --- ADJUST ICONS POSITION RELATIVE TO CONTAINER ---
  static const double _iconsOffsetX = 0.0; // - left, + right
  static const double _iconsOffsetY = 1.0; // - up, + down
  static const double _iconGap = 38.0; // Horizontal spacing between 4 icons

  const CustomBottomNavBar({
    super.key,
    required this.activeIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return SizedBox(
      width: double.infinity,
      height: _containerHeight + bottomInset,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // Background image container
          Positioned.fill(
            child: Transform.translate(
              offset: const Offset(_containerOffsetX, _containerOffsetY),
              child: Transform.scale(
                scale: _containerScale,
                alignment: Alignment.bottomCenter,
                child: Image.asset(
                  'assets/NavbarContainer.png',
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.fill,
                ),
              ),
            ),
          ),

          // Navigation icons on top
          SafeArea(
            top: false,
            bottom: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Transform.translate(
                offset: const Offset(_iconsOffsetX, _iconsOffsetY),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildNavItem(
                      index: 0,
                      activeSvg: 'assets/icon/svg/HomeOn.svg',
                      inactiveSvg: 'assets/icon/svg/HomeOff.svg',
                    ),
                    const SizedBox(width: _iconGap),
                    _buildNavItem(
                      index: 1,
                      activeSvg: 'assets/icon/svg/MateriOn.svg',
                      inactiveSvg: 'assets/icon/svg/MateriOff.svg',
                    ),
                    const SizedBox(width: _iconGap),
                    _buildNavItem(
                      index: 2,
                      activeSvg: 'assets/icon/svg/StarOn.svg',
                      inactiveSvg: 'assets/icon/svg/StarOff.svg',
                    ),
                    const SizedBox(width: _iconGap),
                    _buildNavItem(
                      index: 3,
                      activeSvg: 'assets/icon/svg/AboutOn.svg',
                      inactiveSvg: 'assets/icon/svg/AboutOff.svg',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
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
