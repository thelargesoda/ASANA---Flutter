import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'hadiah_page.dart';

class AboutPage extends StatefulWidget {
  final int currentLevel;
  final String userName;
  final ValueChanged<int>? onLevelChanged;
  final VoidCallback? onOpenHadiah;

  const AboutPage({
    super.key,
    this.currentLevel = 1,
    this.userName = 'Asana',
    this.onLevelChanged,
    this.onOpenHadiah,
  });

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  static const String _starIconAsset = 'assets/icon/Stars.png';
  static const String _leftStar16xAsset = 'assets/LeftStars16x.png';
  static const String _banjirIconAsset = 'assets/icon/Banjir_New.png';
  static const String _longsorIconAsset = 'assets/icon/Longsor_New.png';
  static const String _kebakaranIconAsset = 'assets/icon/Kebakaran_New.png';
  static const String _gempaIconAsset = 'assets/icon/Gempa_New.png';
  static const double _cardGap = 26.0;
  static const double _cardHeight = 128.0; // Stretched a bit more vertically
  static const double _horizontalSidePadding = 28.0; // Slightly narrower cards
  static const double _contentTopPadding =
      88.0; // Higher = pushes content further down
  static const Color _navyAccent = Color(0xFF146399);

  // --- HADIAH STAR POSITION CONTROLS ---
  static const double _leftStarLeft = -30.0;
  static const double _leftStarTop = -22.0;
  static const double _leftStarSize = 56.0;

  static const double _rightStarRight = -14.0;
  static const double _rightStarTop = -18.0;
  static const double _rightStarSize = 32.0;

  int _banjirStars = 0;
  int _longsorStars = 0;
  int _kebakaranStars = 0;
  int _gempaStars = 0;

  bool _banjirClaimed = false;
  bool _longsorClaimed = false;
  bool _kebakaranClaimed = false;
  bool _gempaClaimed = false;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _banjirStars = prefs.getInt('banjir_stars') ?? 0;
      _longsorStars = prefs.getInt('longsor_stars') ?? 0;
      _kebakaranStars = prefs.getInt('kebakaran_stars') ?? 0;
      _gempaStars = prefs.getInt('gempa_stars') ?? 0;

      _banjirClaimed = prefs.getBool('banjir_claimed') ?? false;
      _longsorClaimed = prefs.getBool('longsor_claimed') ?? false;
      _kebakaranClaimed = prefs.getBool('kebakaran_claimed') ?? false;
      _gempaClaimed = prefs.getBool('gempa_claimed') ?? false;
    });
  }

  Future<void> _claimLevel(int level) async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      if (level == 1) {
        _banjirClaimed = true;
        prefs.setBool('banjir_claimed', true);
        widget.onLevelChanged?.call(2);
      } else if (level == 2) {
        _longsorClaimed = true;
        prefs.setBool('longsor_claimed', true);
        widget.onLevelChanged?.call(3);
      } else if (level == 3) {
        _kebakaranClaimed = true;
        prefs.setBool('kebakaran_claimed', true);
        widget.onLevelChanged?.call(4);
      } else if (level == 4) {
        _gempaClaimed = true;
        prefs.setBool('gempa_claimed', true);
        widget.onLevelChanged?.call(5);
      }
    });
  }

  Widget _buildStarIcon({
    double size = 24,
    String? customAsset,
    FilterQuality filterQuality = FilterQuality.medium,
  }) {
    final String assetPath = customAsset ?? _starIconAsset;
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: filterQuality,
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.star_rounded,
          size: size,
          color: const Color(0xFFFADA32),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int totalStars =
        _banjirStars + _longsorStars + _kebakaranStars + _gempaStars;

    return Container(
      width: double.infinity,
      height: 1347,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/Background_About.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            _horizontalSidePadding,
            _contentTopPadding,
            _horizontalSidePadding,
            110,
          ),
          child: Column(
            children: [
              // STATISTIK BINTANG TERKUMPUL
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Terkumpul sebanyak :  $totalStars ',
                    style: const TextStyle(
                      fontFamily: 'Mona Sans',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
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
                  _buildStarIcon(size: 20),
                ],
              ),

              const SizedBox(height: 16),

              // BADGE 1: BANJIR
              _buildBadgeCard(
                levelNum: 1,
                iconAsset: _banjirIconAsset,
                stars: _banjirStars,
                isUnlocked: true,
                isClaimed: _banjirClaimed,
                canClaim: _banjirStars > 0 && !_banjirClaimed,
                onClaim: () => _claimLevel(1),
              ),

              const SizedBox(height: _cardGap),

              // BADGE 2: LONGSOR
              _buildBadgeCard(
                levelNum: 2,
                iconAsset: _longsorIconAsset,
                stars: _longsorStars,
                isUnlocked: _banjirClaimed,
                isClaimed: _longsorClaimed,
                canClaim:
                    _banjirClaimed && _longsorStars > 0 && !_longsorClaimed,
                onClaim: () => _claimLevel(2),
              ),

              const SizedBox(height: _cardGap),

              // BADGE 3: KEBAKARAN
              _buildBadgeCard(
                levelNum: 3,
                iconAsset: _kebakaranIconAsset,
                stars: _kebakaranStars,
                isUnlocked: _longsorClaimed,
                isClaimed: _kebakaranClaimed,
                canClaim:
                    _longsorClaimed &&
                    _kebakaranStars > 0 &&
                    !_kebakaranClaimed,
                onClaim: () => _claimLevel(3),
              ),

              const SizedBox(height: _cardGap),

              // BADGE 4: GEMPA BUMI
              _buildBadgeCard(
                levelNum: 4,
                iconAsset: _gempaIconAsset,
                stars: _gempaStars,
                isUnlocked: _kebakaranClaimed,
                isClaimed: _gempaClaimed,
                canClaim:
                    _kebakaranClaimed && _gempaStars > 0 && !_gempaClaimed,
                onClaim: () => _claimLevel(4),
              ),

              const SizedBox(
                height: 82,
              ), // More space between Level 4 card & Hadiah
              // TOMBOL HADIAH (bigger centered pill with star accents)
              GestureDetector(
                onTap: _gempaClaimed
                    ? () {
                        if (widget.onOpenHadiah != null) {
                          widget.onOpenHadiah!();
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HadiahPage(
                                userName: widget.userName,
                                userLevel: widget.currentLevel,
                              ),
                            ),
                          );
                        }
                      }
                    : null,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 270,
                      height: 56,
                      decoration: BoxDecoration(
                        color: _gempaClaimed
                            ? const Color(0xFFFADA32)
                            : const Color(0xFFD9D9D9),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white, width: 3.5),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Hadiah',
                        style: TextStyle(
                          fontFamily: 'Titan One',
                          fontSize: 23,
                          color: _navyAccent,
                        ),
                      ),
                    ),
                    Positioned(
                      left: _leftStarLeft,
                      top: _leftStarTop,
                      child: _buildStarIcon(
                        size: _leftStarSize,
                        customAsset: _leftStar16xAsset,
                        filterQuality: FilterQuality.none,
                      ),
                    ),
                    Positioned(
                      right: _rightStarRight,
                      top: _rightStarTop,
                      child: _buildStarIcon(size: _rightStarSize),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 76), // More space between Hadiah & Kembali
              // TOMBOL KEMBALI
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFADA32),
                    elevation: 4,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                      side: const BorderSide(color: Colors.white, width: 3),
                    ),
                  ),
                  child: const Text(
                    'Kembali',
                    style: TextStyle(
                      fontFamily: 'Titan One',
                      fontSize: 24,
                      color: _navyAccent,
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

  String _formatThreeLines(String line1, String line2, [String line3 = ' ']) {
    return '$line1\n$line2\n$line3';
  }

  Widget _buildBadgeCard({
    required int levelNum,
    required String iconAsset,
    required int stars,
    required bool isUnlocked,
    required bool isClaimed,
    required bool canClaim,
    required VoidCallback onClaim,
  }) {
    final String titleText = 'level $levelNum';
    String descText;
    if (levelNum == 1) {
      descText = stars >= 3
          ? _formatThreeLines(
              '${widget.userName} paham cara',
              'melakukan mitigasi',
              'banjir',
            )
          : _formatThreeLines('Pemahaman mitigasi', 'banjir masih', 'kurang');
    } else if (levelNum == 2) {
      descText = stars >= 3
          ? _formatThreeLines(
              '${widget.userName} paham cara',
              'melakukan mitigasi',
              'longsor',
            )
          : _formatThreeLines('Pemahaman mitigasi', 'longsor masih', 'kurang');
    } else if (levelNum == 3) {
      descText = stars >= 3
          ? _formatThreeLines(
              '${widget.userName} paham cara',
              'melakukan mitigasi',
              'kebakaran',
            )
          : _formatThreeLines(
              'Pemahaman mitigasi',
              'kebakaran masih',
              'kurang',
            );
    } else {
      descText = stars >= 3
          ? _formatThreeLines(
              '${widget.userName} paham cara',
              'melakukan mitigasi',
              'gempa',
            )
          : _formatThreeLines(
              'Pemahaman mitigasi',
              'gempa bumi masih',
              'kurang',
            );
    }

    final Color bgColor = isUnlocked
        ? const Color(0xFFB0F9FD)
        : const Color(0xFFD9D9D9);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          height: _cardHeight,
          padding: const EdgeInsets.fromLTRB(14, 12, 18, 16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(34),
            border: Border.all(color: const Color(0xFF1988D9), width: 3.5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Circular white badge icon on the left
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(8),
                alignment: Alignment.center,
                child: Image.asset(
                  iconAsset,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.shield_rounded,
                    color: Color(0xFF1E88E5),
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // Title, Star Counter, and Description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          titleText,
                          style: const TextStyle(
                            fontFamily: 'Titan One',
                            fontSize: 22,
                            color: _navyAccent,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$stars',
                              style: const TextStyle(
                                fontFamily: 'Titan One',
                                fontSize: 20,
                                color: _navyAccent,
                              ),
                            ),
                            const SizedBox(width: 6),
                            _buildStarIcon(size: 24),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: 48,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 48),
                        child: Text(
                          descText,
                          maxLines: 3,
                          softWrap: true,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Mona Sans',
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                            height: 1.2,
                            color: Color(0xFF1988D9),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Bottom-right Claim pill button
        Positioned(
          right: 6,
          bottom: -9,
          child: GestureDetector(
            onTap: canClaim ? onClaim : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
              decoration: BoxDecoration(
                color: canClaim
                    ? const Color(0xFFFADA32)
                    : const Color(0xFFD9D9D9),
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                isClaimed ? 'Claimed' : 'Claim',
                style: const TextStyle(
                  fontFamily: 'Titan One',
                  fontSize: 12,
                  color: _navyAccent,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
