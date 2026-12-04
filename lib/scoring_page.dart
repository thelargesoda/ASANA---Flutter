import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';
import 'main_wrapper.dart';

class ScoringPage extends StatefulWidget {
  final String userName;
  final int health;
  final int currentLevel;
  final bool isBanjirGame;
  final bool isKebakaranGame;
  final bool isLongsorGame;
  final bool isGempaGame;

  const ScoringPage({
    super.key,
    this.userName = 'Asana',
    this.health = 3,
    this.currentLevel = 1,
    this.isBanjirGame = false,
    this.isKebakaranGame = false,
    this.isLongsorGame = false,
    this.isGempaGame = false,
  });

  @override
  State<ScoringPage> createState() => _ScoringPageState();
}

class _ScoringPageState extends State<ScoringPage>
    with TickerProviderStateMixin {
  int _resolvedLevel = 1;

  // Star slot visibility & slide-up animations (Slot 1 = Left, Slot 2 = Center-Up, Slot 3 = Right)
  late final List<AnimationController> _starControllers;
  late final List<Animation<Offset>> _starSlideAnimations;
  late final List<Animation<double>> _starFadeAnimations;

  final AudioPlayer _starAudioPlayer = AudioPlayer();
  final AudioPlayer _doneAudioPlayer = AudioPlayer();
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _resolvedLevel = widget.currentLevel;

    // Create 3 independent slide-up + fade-in animation controllers
    _starControllers = List.generate(
      3,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 550),
      ),
    );

    _starSlideAnimations = _starControllers.map((controller) {
      return Tween<Offset>(
        begin: const Offset(0.0, 0.85), // Starts lower and slides up
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOutBack));
    }).toList();

    _starFadeAnimations = _starControllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: controller,
          curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
        ),
      );
    }).toList();

    // Render UI immediately while saving progress and syncing in the background
    _initializeAndSaveProgress();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed) {
        _playStarsSequence();
      }
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    for (final controller in _starControllers) {
      controller.dispose();
    }
    _starAudioPlayer.dispose();
    _doneAudioPlayer.dispose();
    super.dispose();
  }

  Future<void> _initializeAndSaveProgress() async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Pull the latest level and name from local storage to prevent defaults
    final int savedLevel =
        prefs.getInt('logged_user_level') ?? widget.currentLevel;
    final String savedName =
        prefs.getString('logged_user_name') ?? widget.userName;

    int nextLevel = savedLevel;

    // 2. Calculate level progression if the user passed the game (health > 0)
    if (widget.health > 0) {
      if (widget.isBanjirGame && nextLevel < 2) {
        nextLevel = 2;
      } else if (widget.isLongsorGame && nextLevel < 3) {
        nextLevel = 3;
      } else if (widget.isKebakaranGame && nextLevel < 4) {
        nextLevel = 4;
      } else if (widget.isGempaGame && nextLevel < 4) {
        nextLevel = 4;
      }
    }

    // 3. Calculate earned stars and update game-specific records
    final int earnedStars = widget.health > 0 ? widget.health : 0;

    if (widget.isBanjirGame) {
      final int current = prefs.getInt('banjir_stars') ?? 0;
      if (earnedStars > current) {
        await prefs.setInt('banjir_stars', earnedStars);
      }
    } else if (widget.isLongsorGame) {
      final int current = prefs.getInt('longsor_stars') ?? 0;
      if (earnedStars > current) {
        await prefs.setInt('longsor_stars', earnedStars);
      }
    } else if (widget.isKebakaranGame) {
      final int current = prefs.getInt('kebakaran_stars') ?? 0;
      if (earnedStars > current) {
        await prefs.setInt('kebakaran_stars', earnedStars);
      }
    } else if (widget.isGempaGame) {
      final int current = prefs.getInt('gempa_stars') ?? 0;
      if (earnedStars > current) {
        await prefs.setInt('gempa_stars', earnedStars);
      }
    }

    final int totalStars =
        (prefs.getInt('banjir_stars') ?? 0) +
        (prefs.getInt('longsor_stars') ?? 0) +
        (prefs.getInt('kebakaran_stars') ?? 0) +
        (prefs.getInt('gempa_stars') ?? 0);

    // 4. Save updated session back into SharedPreferences permanently
    await prefs.setString('logged_user_name', savedName);
    await prefs.setInt('logged_user_level', nextLevel);
    await prefs.setInt('total_stars', totalStars);

    if (mounted && !_isDisposed && _resolvedLevel != nextLevel) {
      setState(() {
        _resolvedLevel = nextLevel;
      });
    }

    // 5. Sync progress to MySQL backend database in the background
    unawaited(
      ApiService.updateProgress(
        nama: savedName,
        userLevel: nextLevel,
        totalStars: totalStars,
      ).catchError((_) {}),
    );
  }

  Future<void> _playStarsSequence() async {
    final int earnedStars = widget.health.clamp(0, 3);
    // Ascending pitch steps for Star 1, Star 2, Star 3
    const List<double> pitchRates = [1.0, 1.18, 1.38];

    // Small initial pause so the screen settles before Star 1 slides up
    await Future.delayed(const Duration(milliseconds: 350));
    if (_isDisposed) return;

    for (int i = 0; i < earnedStars; i++) {
      if (_isDisposed) return;

      // Play pitched star sound
      try {
        await _starAudioPlayer.stop();
        await _starAudioPlayer.setPlaybackRate(pitchRates[i]);
        await _starAudioPlayer.play(AssetSource('Audio/StarsGot.mp3'));
      } catch (_) {}

      // Slide star i into its slot
      _starControllers[i].forward();

      // Wait ~1.1 seconds between stars (except after the last earned star)
      if (i < earnedStars - 1) {
        await Future.delayed(const Duration(milliseconds: 1100));
      } else {
        // Wait for the final star slide animation to finish before playing ScoringDone
        await Future.delayed(const Duration(milliseconds: 650));
      }
    }

    if (_isDisposed) return;

    // Play ScoringDone.mp3 once all stars have finished calculating/animating (or immediately if 0 stars)
    try {
      await _doneAudioPlayer.stop();
      await _doneAudioPlayer.play(AssetSource('Audio/ScoringDone.mp3'));
    } catch (_) {}
  }

  Widget _buildStarSlot({
    required int index,
    required String assetPath,
    required double size,
    required double verticalOffset,
    required double horizontalOffset,
  }) {
    return SizedBox(
      width: 112,
      height: 136,
      child: Transform.translate(
        offset: Offset(horizontalOffset, verticalOffset),
        child: FadeTransition(
          opacity: _starFadeAnimations[index],
          child: SlideTransition(
            position: _starSlideAnimations[index],
            child: Center(
              child: Image.asset(
                assetPath,
                width: size,
                height: size,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.none,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.star_rounded,
                  size: size,
                  color: const Color(0xFFFADA32),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isFailed = widget.health <= 0;

    String bannerText;
    String messageText;

    if (widget.health >= 3) {
      bannerText = 'GENIUS!';
      messageText = 'Hebat! Kamu\nbenar semua!';
    } else if (widget.health == 2) {
      bannerText = 'GREAT!';
      messageText = 'Hebat! Kamu\nMenyelesaikannya!';
    } else if (widget.health == 1) {
      bannerText = 'GOOD JOB!';
      messageText = 'Kamu pasti bisa\nlebih baik!';
    } else {
      bannerText = 'FAILED';
      messageText = 'Jangan Menyerah!\nCoba Lagi!';
    }

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: SvgPicture.asset(
              'assets/Background_Svg.svg',
              fit: BoxFit.cover,
            ),
          ),
          if (isFailed)
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.6)),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFADA32),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white, width: 3.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      bannerText,
                      style: const TextStyle(
                        fontFamily: 'Titan One',
                        fontSize: 28,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  if (isFailed)
                    Image.asset(
                      'assets/Earth_Mascot_Lose.png',
                      width: 180,
                      height: 180,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Text('🌍', style: TextStyle(fontSize: 100)),
                    )
                  else
                    // Side stars bigger, middle star slightly smaller & elevated with sparkles
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Left star (1/3)
                        _buildStarSlot(
                          index: 0,
                          assetPath: 'assets/icon/Stars16x.png',
                          size: 102,
                          horizontalOffset: 14,
                          verticalOffset: 10,
                        ),
                        const SizedBox(width: 2),
                        // Middle star (2/3) — smaller & slightly higher
                        _buildStarSlot(
                          index: 1,
                          assetPath: 'assets/icon/StarsMiddle16x.png',
                          size: 118,
                          horizontalOffset: 0,
                          verticalOffset: -24,
                        ),
                        const SizedBox(width: 2),
                        // Right star (3/3)
                        _buildStarSlot(
                          index: 2,
                          assetPath: 'assets/icon/Stars16x.png',
                          size: 102,
                          horizontalOffset: -14,
                          verticalOffset: 10,
                        ),
                      ],
                    ),
                  const SizedBox(height: 36),
                  Text(
                    messageText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Titan One',
                      fontSize: 26,
                      height: 1.3,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          offset: Offset(0, 3),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(flex: 3),
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () async {
                          // Read live verified credentials right before leaving
                          final prefs = await SharedPreferences.getInstance();
                          final activeName =
                              prefs.getString('logged_user_name') ??
                              widget.userName;
                          final activeLevel =
                              prefs.getInt('logged_user_level') ??
                              _resolvedLevel;

                          if (!context.mounted) return;

                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => MainWrapper(
                                userName: activeName,
                                userLevel: activeLevel,
                                initialIndex: 0,
                              ),
                            ),
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFADA32),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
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
                            color: Color(0xFF146399),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
