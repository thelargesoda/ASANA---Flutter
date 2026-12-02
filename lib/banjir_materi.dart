import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import 'banjir_game.dart';

class _MateriChatTopic {
  final String id;
  final String question;
  final String answer;

  const _MateriChatTopic({
    required this.id,
    required this.question,
    required this.answer,
  });
}

class _ChatEntry {
  final bool isMascot;
  final String text;
  final bool isSpeaking;

  const _ChatEntry({
    required this.isMascot,
    required this.text,
    this.isSpeaking = false,
  });

  _ChatEntry copyWith({bool? isSpeaking}) {
    return _ChatEntry(
      isMascot: isMascot,
      text: text,
      isSpeaking: isSpeaking ?? this.isSpeaking,
    );
  }
}

class BanjirMateriPage extends StatefulWidget {
  final int userLevel;
  final String userName;

  const BanjirMateriPage({
    super.key,
    this.userLevel = 1,
    this.userName = 'Asana',
  });

  @override
  State<BanjirMateriPage> createState() => _BanjirMateriPageState();
}

class _BanjirMateriPageState extends State<BanjirMateriPage> {
  static const String _idleAsset = 'assets/MascotFaceAnimIdle.gif';
  static const String _speakAsset = 'assets/MascotFaceAnimSpeak.gif';

  late final YoutubePlayerController _controller;
  final ScrollController _chatScrollController = ScrollController();
  Timer? _speakTimer;

  static const List<_MateriChatTopic> _topics = [
    _MateriChatTopic(
      id: 'apa_itu_banjir',
      question: 'Apa itu banjir?',
      answer: 'Banjir adalah peristiwa saat air meluap dan menggenangi daratan yang biasanya kering. Hal ini terjadi karena sungai atau saluran air tidak sanggup lagi menampung air hujan yang turun terlalu banyak.',
    ),
    _MateriChatTopic(
      id: 'kenapa_banjir',
      question: 'Kenapa banjir bisa terjadi?',
      answer: 'Banjir sering terjadi karena hujan deras terus-menerus, membuang sampah ke sungai, dan berkurangnya pohon penyerap air. Sampah yang menumpuk bikin saluran air mampet sehingga air meluap ke jalan dan rumah.',
    ),
    _MateriChatTopic(
      id: 'bahaya_banjir',
      question: 'Apa bahaya saat banjir?',
      answer: 'Air banjir yang deras bisa menyeret benda berat dan membahayakan orang yang berjalan di dalamnya. Selain itu, air banjir yang kotor juga membawa kuman penyakit seperti gatal-gatal dan diare.',
    ),
    _MateriChatTopic(
      id: 'siap_siaga_banjir',
      question: 'Cara siap siaga banjir',
      answer: 'Jangan membuang sampah sembarangan ke selokan atau sungai, ya! Jika air mulai masuk ke rumah, segera matikan aliran listrik dan ajak keluarga mengungsi ke tempat yang lebih tinggi.',
    ),
  ];

  final List<_ChatEntry> _chatHistory = [
    const _ChatEntry(
      isMascot: true,
      text: 'Apa yang mau kamu tau?',
      isSpeaking: true,
    ),
  ];
  final Set<String> _usedTopicIds = {};
  String? _selectedTopicId;

  @override
  void initState() {
    super.initState();
    _selectedTopicId = _topics.first.id;
    _controller = YoutubePlayerController.fromVideoId(
      videoId: 'b5wjvTA4ao4',
      autoPlay: false,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        mute: false,
        loop: false,
        strictRelatedVideos: true,
      ),
    );
    _scheduleSpeakStop(const Duration(milliseconds: 1800));
  }

  @override
  void dispose() {
    _speakTimer?.cancel();
    _chatScrollController.dispose();
    _controller.close();
    super.dispose();
  }

  void _setAllMascotSpeaking(bool speaking) {
    for (int i = 0; i < _chatHistory.length; i++) {
      if (_chatHistory[i].isMascot && _chatHistory[i].isSpeaking != speaking) {
        _chatHistory[i] = _chatHistory[i].copyWith(isSpeaking: speaking);
      }
    }
  }

  void _scheduleSpeakStop(Duration duration) {
    _speakTimer?.cancel();
    _speakTimer = Timer(duration, () {
      if (!mounted) return;
      setState(() {
        _setAllMascotSpeaking(false);
      });
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _selectTopic(_MateriChatTopic topic) {
    if (_usedTopicIds.contains(topic.id)) return;
    setState(() {
      _selectedTopicId = topic.id;
    });
  }

  void _sendSelectedTopic() {
    if (_selectedTopicId == null || _usedTopicIds.contains(_selectedTopicId)) {
      return;
    }

    final _MateriChatTopic? chosen = _topics
        .cast<_MateriChatTopic?>()
        .firstWhere((t) => t?.id == _selectedTopicId, orElse: () => null);
    if (chosen == null) return;

    final int speakMs = (chosen.answer.length * 32).clamp(2200, 4800);

    setState(() {
      _setAllMascotSpeaking(false);
      _usedTopicIds.add(chosen.id);
      _chatHistory.add(_ChatEntry(isMascot: false, text: chosen.question));
      _chatHistory.add(
        _ChatEntry(isMascot: true, text: chosen.answer, isSpeaking: true),
      );

      final nextAvailable = _topics.cast<_MateriChatTopic?>().firstWhere(
        (t) => t != null && !_usedTopicIds.contains(t.id),
        orElse: () => null,
      );
      _selectedTopicId = nextAvailable?.id;
    });

    _scheduleSpeakStop(Duration(milliseconds: speakMs));
    _scrollToBottom();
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
                    BanjirGamePage(userLevel: widget.userLevel),
              ),
            );
          },
        );
      },
    );
  }

  List<_MateriChatTopic> get _availableTopics {
    return _topics.where((t) => !_usedTopicIds.contains(t.id)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final bool canSend =
        _selectedTopicId != null && !_usedTopicIds.contains(_selectedTopicId);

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

              // MAIN CHAT CONTENT CARD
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
                      const Padding(
                        padding: EdgeInsets.fromLTRB(22, 18, 22, 10),
                        child: Center(
                          child: Text(
                            'Banjir',
                            style: TextStyle(
                              fontFamily: 'Titan One',
                              fontSize: 32,
                              color: Color(0xFF1E88E5),
                            ),
                          ),
                        ),
                      ),

                      Expanded(
                        child: ListView(
                          controller: _chatScrollController,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          children: [
                            for (final entry in _chatHistory)
                              entry.isMascot
                                  ? _buildMascotBubble(
                                      entry.text,
                                      isSpeaking: entry.isSpeaking,
                                    )
                                  : _buildUserBubble(entry.text),
                            if (_availableTopics.isNotEmpty)
                              _buildOptionsSelector(canSend),
                          ],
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
                                      color: Color.fromARGB(255, 0, 0, 0),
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

  Widget _buildMascotAvatar({required bool isSpeaking}) {
    final String assetPath = isSpeaking ? _speakAsset : _idleAsset;

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          assetPath,
          key: ValueKey(assetPath),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.public_rounded,
            color: Color(0xFF1E88E5),
            size: 28,
          ),
        ),
      ),
    );
  }

  Widget _buildMascotBubble(String text, {required bool isSpeaking}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMascotAvatar(isSpeaking: isSpeaking),
          const SizedBox(width: 10),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFFADA32),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                  bottomLeft: Radius.circular(6),
                ),
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                text,
                style: const TextStyle(
                  fontFamily: 'OpenSans',
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  height: 1.42,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserBubble(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 260),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFADA32),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(22),
              topRight: Radius.circular(22),
              bottomLeft: Radius.circular(22),
              bottomRight: Radius.circular(6),
            ),
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'OpenSans',
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
              color: Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionsSelector(bool canSend) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _availableTopics.map((topic) {
                final bool isSelected = _selectedTopicId == topic.id;
                final bool isUsed = _usedTopicIds.contains(topic.id);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    onTap: isUsed ? null : () => _selectTopic(topic),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: isUsed
                            ? const Color(0xFFCBD5E1)
                            : isSelected
                            ? const Color(0xFFFADA32)
                            : const Color(0xFFD9DEE3),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(22),
                          topRight: Radius.circular(22),
                          bottomLeft: Radius.circular(22),
                          bottomRight: Radius.circular(6),
                        ),
                        border: Border.all(
                          color: isUsed
                              ? Colors.white.withValues(alpha: 0.5)
                              : Colors.white,
                          width: 2.5,
                        ),
                        boxShadow: isUsed
                            ? null
                            : const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                      ),
                      child: Text(
                        topic.question,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'OpenSans',
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: isUsed ? Colors.black45 : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: canSend ? _sendSelectedTopic : null,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: canSend ? 1.0 : 0.45,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF20A3FD),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Kirim',
                style: TextStyle(
                  fontFamily: 'OpenSans',
                  fontWeight: FontWeight.w700,
                  fontSize: 11.5,
                  color: Color(0xFF1988D9),
                ),
              ),
            ],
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
          // Full-screen Aturan.svg background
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

          // Overlaid Countdown / Mulai button at the bottom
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
