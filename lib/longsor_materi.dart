import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import 'longsor_game.dart';

class LongsorMateriPage extends StatefulWidget {
  final int userLevel;
  final String userName; // 1. Add this

  const LongsorMateriPage({
    super.key,
    this.userLevel = 1,
    this.userName = 'Asana', // 2. Add default fallback
  });

  @override
  State<LongsorMateriPage> createState() => _LongsorMateriPageState();
}

class _LongsorMateriPageState extends State<LongsorMateriPage> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: 'Gw8_drgDCfU',
      autoPlay: false,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        mute: false,
        loop: false,
        strictRelatedVideos: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  void _goBackToMain() {
    _controller.pauseVideo();
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _openAturanCountdown() {
    _controller.pauseVideo();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _AturanCountdownDialog(
          onStartQuiz: () {
            Navigator.of(dialogContext).pop();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    LongsorGamePage(userLevel: widget.userLevel),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/Main_Background2.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const SizedBox(height: 10),

              // YOUTUBE VIDEO PLAYER
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.9),
                      width: 2.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: YoutubePlayer(controller: _controller),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // MAIN CONTENT CARD
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFB0F9FD),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(36),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(22, 20, 22, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Center(
                                child: Text(
                                  'Longsor',
                                  style: TextStyle(
                                    fontFamily: 'Titan One',
                                    fontSize: 32,
                                    color: Color(0xFF1E88E5),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Tanah longsor biasanya terjadi di daerah perbukitan atau tebing. Karena hujan deras yang terus-menerus, tanah tebing menjadi sangat basah, gembur, dan akhirnya merosot ke bawah membawa batu dan pohon dengan sangat cepat. Mitigasi tanah longsor adalah melatih insting detektifmu untuk melihat tanda-tanda alam sebelum tanah itu benar-benar jatuh menimpa pemukiman.',
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                  fontFamily: 'OpenSans',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                  height: 1.45,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Apa yang harus dilakukan?',
                                style: TextStyle(
                                  fontFamily: 'OpenSans',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _buildBulletItem(
                                boldPrefix: 'Waspada Tanda Longsor: ',
                                text: 'Laporkan jika hujan deras berhari-hari, air sungai keruh/surut mendadak, atau ada retakan tanah dan pohon miring.',
                              ),
                              _buildBulletItem(
                                boldPrefix: 'Lari Menyamping: ',
                                text: 'Jika mendengar gemuruh dari bukit, lari menyamping ke tempat datar bukan lurus ke bawah.',
                              ),
                              _buildBulletItem(
                                boldPrefix: 'Jauhi Lokasi: ',
                                text: 'Jangan dekati area bekas longsor karena sangat rawan terjadi longsor susulan.',
                              ),
                            ],
                          ),
                        ),
                      ),

                      // BOTTOM BUTTONS
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 56,
                                decoration: BoxDecoration(
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 6,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                child: ElevatedButton(
                                  onPressed: _openAturanCountdown,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFADA32),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(28),
                                      side: const BorderSide(
                                        color: Colors.white,
                                        width: 3.5,
                                      ),
                                    ),
                                  ),
                                  child: const Text(
                                    'Quiz',
                                    style: TextStyle(
                                      fontFamily: 'Titan One',
                                      fontSize: 24,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: _goBackToMain,
                              child: Image.asset(
                                'assets/icon/HomePageIconOn.png',
                                width: 56,
                                height: 56,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFADA32),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 3.5,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Colors.black26,
                                            blurRadius: 6,
                                            offset: Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.home_rounded,
                                        size: 28,
                                        color: Colors.white,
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildBulletItem({
    required String boldPrefix,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '•  ',
            style: TextStyle(
              fontFamily: 'OpenSans',
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontFamily: 'OpenSans',
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  height: 1.4,
                  color: Colors.black87,
                ),
                children: [
                  TextSpan(
                    text: boldPrefix,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(text: text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AturanCountdownDialog extends StatefulWidget {
  final VoidCallback onStartQuiz;

  const _AturanCountdownDialog({required this.onStartQuiz});

  @override
  State<_AturanCountdownDialog> createState() => _AturanCountdownDialogState();
}

class _AturanCountdownDialogState extends State<_AturanCountdownDialog> {
  int _secondsLeft = 5;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsLeft > 0) {
        setState(() {
          _secondsLeft--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isFinished = _secondsLeft <= 0;

    return Dialog.fullscreen(
      backgroundColor: const Color(0xFFB4F9FC),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: SvgPicture.asset(
              'assets/Aturan.svg',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.fill,
              placeholderBuilder: (context) =>
                  const Center(child: CircularProgressIndicator()),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(36, 0, 36, 36),
                child: !isFinished
                    ? Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          color: const Color(0xFFB4F9FC),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF20A3FD),
                            width: 4.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '$_secondsLeft',
                          style: const TextStyle(
                            fontFamily: 'Titan One',
                            fontSize: 32,
                            color: Color(0xFF20A3FD),
                          ),
                        ),
                      )
                    : SizedBox(
                        width: double.infinity,
                        height: 62,
                        child: ElevatedButton(
                          onPressed: widget.onStartQuiz,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFADA32),
                            elevation: 5,
                            shadowColor: Colors.black26,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32),
                              side: const BorderSide(
                                color: Colors.white,
                                width: 4,
                              ),
                            ),
                          ),
                          child: const Text(
                            'Mulai',
                            style: TextStyle(
                              fontFamily: 'Titan One',
                              fontSize: 28,
                              color: Colors.black,
                            ),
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
