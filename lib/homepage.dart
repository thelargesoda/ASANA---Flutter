import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  final VoidCallback? onMateriPressed;
  final int userLevel;
  final String userName;

  const HomePage({
    super.key,
    this.onMateriPressed,
    this.userLevel = 1,
    this.userName = 'Asana',
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slideController;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );
    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. FIXED BACKGROUND (Does not move or scroll)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/Main_Background2Long.png'),
                  fit: BoxFit.fill,
                ),
              ),
            ),
          ),

          // 2. SCROLLABLE CONTENT WITH FIXED 1172px HEIGHT + SLIDE-UP ENTRY
          SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: SizedBox(
                width: double.infinity,
                height: 1172,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 85), // Spacing for Fixed Top Bar
                        // Title Text (placement kept as you like)
                        const Text(
                          "Ayo Bermain \nBersama BUMA",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Titan One',
                            fontSize: 35,
                            height: 1.1,
                            color: Color(0xFFFADA32),
                            shadows: [
                              Shadow(
                                color: Color(0xFF1E88E5),
                                offset: Offset(2, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),

                        // Mascot Animation closer to "Lets' Play with BUMA"
                        Transform.translate(
                          offset: const Offset(0, -100),
                          child: SizedBox(
                            height: 500,
                            child: Center(
                              child: Transform.flip(
                                flipX: true,
                                child: Image.asset(
                                  'assets/MascotAnimIdle.gif',
                                  height: 500,
                                  width: 500,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Introduction container
                        Transform.translate(
                          offset: const Offset(0, -200),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 20,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFB4F9FC),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: const Color(0xFF1988D9),
                                width: 3.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 7),
                                ),
                              ],
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Halo teman-teman jagoan!\nPerkenalkan, aku BUMA!',
                                  style: TextStyle(
                                    fontFamily: 'Mona Sans',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                    color: Color(0xFF146399),
                                    height: 1.25,
                                  ),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Aku adalah Sahabat Siaga Bencana kalian! Tugas utamaku adalah menemani dan melatih anak-anak hebat seperti kalian supaya bisa jadi pahlawan keselamatan untuk diri sendiri dan orang-orang tersayang.',
                                  style: TextStyle(
                                    fontFamily: 'Mona Sans',
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.5,
                                    color: Color(0xFF146399),
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // "Materi" Button pulled up to sit right below the introduction box
                        Transform.translate(
                          offset: const Offset(0, -180),
                          child: SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: ElevatedButton(
                              onPressed: () {
                                widget.onMateriPressed?.call();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFADA32),
                                elevation: 6,
                                shadowColor: Colors.black45,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  side: const BorderSide(
                                    color: Colors.white,
                                    width: 4,
                                  ),
                                ),
                              ),
                              child: const Text(
                                'Materi',
                                style: TextStyle(
                                  fontFamily: 'Titan One',
                                  fontSize: 28,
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}
