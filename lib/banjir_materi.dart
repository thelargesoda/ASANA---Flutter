import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import 'banjir_game.dart';

enum _ChatStage { videoCheck, waitingWatched, topics }

class _MateriChatOption {
  final String id;
  final String label;
  final String? reply;
  final _ChatStage? nextStage;
  final bool markTopicUsed;

  const _MateriChatOption({
    required this.id,
    required this.label,
    this.reply,
    this.nextStage,
    this.markTopicUsed = false,
  });
}

class _ChatEntry {
  final bool isMascot;
  final String fullText;
  final int visibleChars;
  final bool isSpeaking;

  const _ChatEntry({
    required this.isMascot,
    required this.fullText,
    required this.visibleChars,
    this.isSpeaking = false,
  });

  String get displayText =>
      fullText.substring(0, visibleChars.clamp(0, fullText.length));

  bool get isTyping => visibleChars < fullText.length;

  _ChatEntry copyWith({int? visibleChars, bool? isSpeaking}) {
    return _ChatEntry(
      isMascot: isMascot,
      fullText: fullText,
      visibleChars: visibleChars ?? this.visibleChars,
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

class _BanjirMateriPageState extends State<BanjirMateriPage>
    with SingleTickerProviderStateMixin {
  static const String _idleAsset = 'assets/MascotFaceAnimIdle.gif';
  static const String _speakAsset = 'assets/MascotFaceAnimSpeak.gif';
  static const String _homeSvgAsset = 'assets/icon/svg/HomeOn.svg';
  static const String _bottomContainerAsset =
      'assets/ButtonContainerMateri.png';

  late final YoutubePlayerController _controller;
  late final AnimationController _optionsAnimController;
  late final Animation<Offset> _optionsSlideAnim;
  late final Animation<double> _optionsFadeAnim;

  final ScrollController _chatScrollController = ScrollController();
  Timer? _typingTimer;

  static const List<_MateriChatOption> _videoCheckOptions = [
    _MateriChatOption(
      id: 'video_sudah',
      label: 'Sudah',
      reply: 'Apa yang mau kamu tau?',
      nextStage: _ChatStage.topics,
    ),
    _MateriChatOption(
      id: 'video_belum',
      label: 'Belum',
      reply: 'Ayo tonton video nya dulu ya, kalau sudah, kita lanjut!',
      nextStage: _ChatStage.waitingWatched,
    ),
  ];

  static const List<_MateriChatOption> _waitingWatchedOptions = [
    _MateriChatOption(
      id: 'aku_sudah_tonton',
      label: 'Aku sudah tonton',
      reply: 'Apa yang mau kamu tau?',
      nextStage: _ChatStage.topics,
    ),
  ];

  static const List<_MateriChatOption> _topicOptions = [
    _MateriChatOption(
      id: 'apa_itu_banjir',
      label: 'Apa itu banjir?',
      reply: 'Banjir adalah peristiwa saat air meluap dan menggenangi daratan yang biasanya kering. Hal ini terjadi karena sungai atau saluran air tidak sanggup lagi menampung air hujan yang turun terlalu banyak.',
      markTopicUsed: true,
    ),
    _MateriChatOption(
      id: 'kenapa_banjir',
      label: 'Kenapa banjir bisa terjadi?',
      reply: 'Banjir sering terjadi karena hujan deras terus-menerus, membuang sampah ke sungai, dan berkurangnya pohon penyerap air. Sampah yang menumpuk bikin saluran air mampet sehingga air meluap ke jalan dan rumah.',
      markTopicUsed: true,
    ),
    _MateriChatOption(
      id: 'bahaya_banjir',
      label: 'Apa bahaya saat banjir?',
      reply: 'Air banjir yang deras bisa menyeret benda berat dan membahayakan orang yang berjalan di dalamnya. Selain itu, air banjir yang kotor juga membawa kuman penyakit seperti gatal-gatal dan diare.',
      markTopicUsed: true,
    ),
    _MateriChatOption(
      id: 'siap_siaga_banjir',
      label: 'Cara siap siaga banjir',
      reply: 'Jangan membuang sampah sembarangan ke selokan atau sungai, ya! Jika air mulai masuk ke rumah, segera matikan aliran listrik dan ajak keluarga mengungsi ke tempat yang lebih tinggi.',
      markTopicUsed: true,
    ),
  ];

  late final List<_ChatEntry> _chatHistory;
  final Set<String> _usedTopicIds = {};
  _ChatStage _stage = _ChatStage.videoCheck;
  String? _selectedOptionId;
  bool _isMascotTyping = false;

  @override
  void initState() {
    super.initState();

    const String openingPrompt = 'Apakah kamu sudah menonton video?';
    _chatHistory = [
      const _ChatEntry(
        isMascot: true,
        fullText: openingPrompt,
        visibleChars: 0,
        isSpeaking: true,
      ),
    ];

    _optionsAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _optionsSlideAnim =
        Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _optionsAnimController,
            curve: Curves.easeOutCubic,
          ),
        );
    _optionsFadeAnim = CurvedAnimation(
      parent: _optionsAnimController,
      curve: Curves.easeOut,
    );

    _selectedOptionId = _videoCheckOptions.first.id;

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

    _startTypingAtIndex(_chatHistory.length - 1);
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _optionsAnimController.dispose();
    _chatScrollController.dispose();
    _controller.close();
    super.dispose();
  }

  List<_MateriChatOption> get _currentOptions {
    switch (_stage) {
      case _ChatStage.videoCheck:
        return _videoCheckOptions;
      case _ChatStage.waitingWatched:
        return _waitingWatchedOptions;
      case _ChatStage.topics:
        return _topicOptions
            .where((opt) => !_usedTopicIds.contains(opt.id))
            .toList();
    }
  }

  void _syncSelectedOption() {
    final opts = _currentOptions;
    if (opts.isEmpty) {
      _selectedOptionId = null;
      return;
    }
    final bool stillValid = opts.any((o) => o.id == _selectedOptionId);
    if (!stillValid) {
      _selectedOptionId = opts.first.id;
    }
  }

  void _startTypingAtIndex(int index) {
    _typingTimer?.cancel();
    _optionsAnimController.reset();

    if (index < 0 || index >= _chatHistory.length) {
      setState(() => _isMascotTyping = false);
      _optionsAnimController.forward();
      return;
    }

    final String fullText = _chatHistory[index].fullText;
    if (fullText.isEmpty) {
      setState(() {
        _chatHistory[index] = _chatHistory[index].copyWith(
          visibleChars: 0,
          isSpeaking: false,
        );
        _isMascotTyping = false;
      });
      _optionsAnimController.forward();
      return;
    }

    setState(() {
      _isMascotTyping = true;
      for (int i = 0; i < _chatHistory.length; i++) {
        if (_chatHistory[i].isMascot) {
          _chatHistory[i] = _chatHistory[i].copyWith(isSpeaking: i == index);
        }
      }
    });

    int currentChars = 0;
    _typingTimer = Timer.periodic(const Duration(milliseconds: 28), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      currentChars++;
      if (currentChars >= fullText.length) {
        timer.cancel();
        setState(() {
          _chatHistory[index] = _chatHistory[index].copyWith(
            visibleChars: fullText.length,
            isSpeaking: false,
          );
          _isMascotTyping = false;
          _syncSelectedOption();
        });
        _scrollToBottom();
        _optionsAnimController.forward(from: 0.0);
      } else {
        setState(() {
          _chatHistory[index] = _chatHistory[index].copyWith(
            visibleChars: currentChars,
            isSpeaking: true,
          );
        });
      }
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

  void _selectOption(_MateriChatOption option) {
    if (_isMascotTyping) return;
    if (option.markTopicUsed && _usedTopicIds.contains(option.id)) return;

    setState(() {
      _selectedOptionId = option.id;
    });
  }

  void _sendSelectedOption() {
    if (_isMascotTyping || _selectedOptionId == null) return;

    final _MateriChatOption? chosen = _currentOptions
        .cast<_MateriChatOption?>()
        .firstWhere((o) => o?.id == _selectedOptionId, orElse: () => null);
    if (chosen == null) return;
    if (chosen.markTopicUsed && _usedTopicIds.contains(chosen.id)) return;

    int? replyIndex;

    setState(() {
      if (chosen.markTopicUsed) {
        _usedTopicIds.add(chosen.id);
      }

      _chatHistory.add(
        _ChatEntry(
          isMascot: false,
          fullText: chosen.label,
          visibleChars: chosen.label.length,
          isSpeaking: false,
        ),
      );

      if (chosen.reply != null) {
        _chatHistory.add(
          _ChatEntry(
            isMascot: true,
            fullText: chosen.reply!,
            visibleChars: 0,
            isSpeaking: true,
          ),
        );
        replyIndex = _chatHistory.length - 1;
      }

      if (chosen.nextStage != null) {
        _stage = chosen.nextStage!;
      }

      _syncSelectedOption();
    });

    _scrollToBottom();

    if (replyIndex != null) {
      _startTypingAtIndex(replyIndex!);
    } else {
      _optionsAnimController.forward(from: 0.0);
    }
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

  @override
  Widget build(BuildContext context) {
    final options = _currentOptions;
    final bool canSend =
        !_isMascotTyping &&
        _selectedOptionId != null &&
        options.any(
          (o) =>
              o.id == _selectedOptionId &&
              !(o.markTopicUsed && _usedTopicIds.contains(o.id)),
        );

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

              // FULL-HEIGHT CYAN CHAT AREA + OVERLAID BOTTOM CONTAINER PNG & BUTTONS
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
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
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  4,
                                  16,
                                  116,
                                ),
                                children: [
                                  for (final entry in _chatHistory)
                                    entry.isMascot
                                        ? _buildMascotBubble(
                                            entry.displayText,
                                            isSpeaking: entry.isSpeaking,
                                          )
                                        : _buildUserBubble(entry.displayText),
                                  if (!_isMascotTyping && options.isNotEmpty)
                                    SlideTransition(
                                      position: _optionsSlideAnim,
                                      child: FadeTransition(
                                        opacity: _optionsFadeAnim,
                                        child: _buildOptionsSelector(
                                          options,
                                          canSend,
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

                    // OVERLAID PNG CONTAINER SHAPE (move/resize freely without affecting layout or bg)
                    Positioned(
                      left: -14,
                      right: -14,
                      bottom: -50,
                      height: 200,
                      child: Transform.translate(
                        offset: const Offset(0, 0),
                        child: Image.asset(
                          _bottomContainerAsset,
                          fit: BoxFit.fill,
                          errorBuilder: (context, error, stackTrace) =>
                              const SizedBox.shrink(),
                        ),
                      ),
                    ),

                    // OVERLAID KUIS BUTTON & HOME SVG
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: -1,
                      child: SafeArea(
                        top: false,
                        bottom: true,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(22, 18, 22, 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 56,
                                  child: ElevatedButton(
                                    onPressed: _openAturanCountdown,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFADA32),
                                      elevation: 4,
                                      shadowColor: Colors.black26,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(28),
                                        side: const BorderSide(
                                          color: Colors.white,
                                          width: 3.5,
                                        ),
                                      ),
                                    ),
                                    child: const Text(
                                      'Kuis',
                                      style: TextStyle(
                                        fontFamily: 'Titan One',
                                        fontSize: 26,
                                        color: Color(0xFF146399),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: _goBackToMain,
                                child: SizedBox(
                                  width: 62,
                                  height: 62,
                                  child: SvgPicture.asset(
                                    _homeSvgAsset,
                                    width: 62,
                                    height: 62,
                                    fit: BoxFit.contain,
                                    placeholderBuilder: (context) => const Icon(
                                      Icons.home_rounded,
                                      size: 32,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
    );
  }

  Widget _buildMascotAvatar({required bool isSpeaking}) {
    final String assetPath = isSpeaking ? _speakAsset : _idleAsset;

    return Transform.translate(
      offset: const Offset(-20, -15),
      child: Transform.flip(
        flipX: true,
        child: Image.asset(
          assetPath,
          key: ValueKey(assetPath),
          width: 116,
          height: 116,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.public_rounded,
            color: Color(0xFF1E88E5),
            size: 56,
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
          const SizedBox(width: 2),
          Flexible(
            child: Transform.translate(
              offset: const Offset(-40, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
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
                    fontFamily: 'Mona Sans',
                    fontWeight: FontWeight.w400,
                    fontSize: 13.5,
                    height: 1.42,
                    color: Colors.black87,
                  ),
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

  Widget _buildOptionsSelector(List<_MateriChatOption> options, bool canSend) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: options.map((option) {
                final bool isSelected = _selectedOptionId == option.id;
                final bool isUsed =
                    option.markTopicUsed && _usedTopicIds.contains(option.id);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    onTap: isUsed ? null : () => _selectOption(option),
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
                        option.label,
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
                onTap: canSend ? _sendSelectedOption : null,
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
