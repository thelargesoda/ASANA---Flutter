import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import 'kebakaran_game.dart';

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

class _BumaQuizLine {
  final String fullText;
  final List<String> boldPhrases;
  final bool showContinuePrompt;

  const _BumaQuizLine({
    required this.fullText,
    this.boldPhrases = const [],
    this.showContinuePrompt = true,
  });
}

class KebakaranMateriPage extends StatefulWidget {
  final int userLevel;
  final String userName;

  const KebakaranMateriPage({
    super.key,
    this.userLevel = 1,
    this.userName = 'Asana',
  });

  @override
  State<KebakaranMateriPage> createState() => _KebakaranMateriPageState();
}

class _KebakaranMateriPageState extends State<KebakaranMateriPage>
    with TickerProviderStateMixin {
  static const String _idleAsset = 'assets/MascotFaceAnimIdle.gif';
  static const String _speakAsset = 'assets/MascotFaceAnimSpeak.gif';
  static const String _bumaSheetAsset = 'assets/MascotChat.png';
  static const String _homeSvgAsset = 'assets/icon/svg/HomeOn.svg';
  static const String _bottomContainerAsset =
      'assets/ButtonContainerMateri.png';
  static const String _chatBubbleSfxAsset = 'Audio/Chatbubble.mp3';

  static const int _totalQuizQuestions = 5;
  static const int _unlockDelaySeconds = 5;

  late final YoutubePlayerController _controller;
  late final AnimationController _optionsAnimController;
  late final Animation<Offset> _optionsSlideAnim;
  late final Animation<double> _optionsFadeAnim;
  late final AudioPlayer _chatSfxPlayer;

  // Slide-up Buma quiz sheet controllers & state
  late final AnimationController _quizSheetController;
  late final Animation<Offset> _quizSheetSlideAnim;
  bool _showQuizSheet = false;
  int _quizLineIndex = 0;
  int _quizTypedChars = 0;
  Timer? _quizTypingTimer;

  bool _hasFinalLineFinishedTyping = false;
  bool _isMulaiUnlocked = false;
  int _remainingUnlockSeconds = _unlockDelaySeconds;
  Timer? _unlockTimer;

  final ScrollController _chatScrollController = ScrollController();
  Timer? _typingTimer;

  static const List<_BumaQuizLine> _quizDialogues = [
    _BumaQuizLine(
      fullText:
          'Untuk kuis ini, ada 5 Soal yang harus kamu jawab dengan benar!',
      boldPhrases: ['5 Soal', 'benar!'],
      showContinuePrompt: true,
    ),
    _BumaQuizLine(
      fullText: 'Tenang aja, kuis nya tidak menggunakan waktu.',
      boldPhrases: ['waktu'],
      showContinuePrompt: true,
    ),
    _BumaQuizLine(
      fullText: 'Buma berikan kesempatan 3 hati, otomatis berkurang 1 jika kamu salah menjawab.',
      boldPhrases: ['3 hati'],
      showContinuePrompt: true,
    ),
    _BumaQuizLine(
      fullText: 'Bintang ditentukan sesuai hati yang tersisa, jika hati habis maka kamu dinyatakan Gagal!',
      boldPhrases: ['Gagal!'],
      showContinuePrompt: true,
    ),
    _BumaQuizLine(
      fullText: 'Selamat mengerjakan, kamu pasti bisa!',
      boldPhrases: ['Selamat mengerjakan, kamu pasti bisa!'],
      showContinuePrompt: false,
    ),
  ];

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
      id: 'kenapa_kebakaran_terjadi',
      label: 'Kenapa kebakaran terjadi?',
      reply: 'Kebakaran bisa terjadi karena bermain korek api sembarangan, lupa mematikan kompor, atau colokan listrik yang menumpuk terlalu banyak hingga panas dan memercikkan api.',
      markTopicUsed: true,
    ),
    _MateriChatOption(
      id: 'benda_yang_mudah_terbakar',
      label: 'Benda yang mudah terbakar',
      reply: 'Kertas, kain, kayu kering, bensin, dan tabung gas adalah benda yang sangat cepat menyambar api. Jauhkan benda-benda ini dari kompor, lilin, atau sumber panas lainnya, ya!',
      markTopicUsed: true,
    ),
    _MateriChatOption(
      id: 'cara_menyelamatkan_diri',
      label: 'Cara menyelamatkan diri',
      reply: 'Jika ada asap tebal, merangkaklah di lantai karena udara bersih ada di bagian bawah, lalu tutup hidung dengan kain basah. Segera keluar rumah lewat jalur aman dan jangan bersembunyi di kamar!',
      markTopicUsed: true,
    ),
    _MateriChatOption(
      id: 'siapa_yang_harus_dihubungi',
      label: 'Siapa yang harus dihubungi?',
      reply: 'Setelah berhasil keluar ke tempat aman, segera minta bantuan orang dewasa di sekitar untuk menelepon Pemadam Kebakaran di nomor 113. Ingat, jangan pernah masuk kembali ke dalam rumah yang terbakar!',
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

    _chatSfxPlayer = AudioPlayer();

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

    _quizSheetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _quizSheetSlideAnim =
        Tween<Offset>(begin: const Offset(0, 1.05), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _quizSheetController,
            curve: Curves.easeOutCubic,
          ),
        );

    _selectedOptionId = _videoCheckOptions.first.id;

    _controller = YoutubePlayerController.fromVideoId(
      videoId: '8knSch3wOoI',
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
    _quizTypingTimer?.cancel();
    _unlockTimer?.cancel();
    _optionsAnimController.dispose();
    _quizSheetController.dispose();
    _chatScrollController.dispose();
    _chatSfxPlayer.dispose();
    _controller.close();
    super.dispose();
  }

  Future<void> _playChatBubbleSfx() async {
    try {
      await _chatSfxPlayer.stop();
      await _chatSfxPlayer.play(AssetSource(_chatBubbleSfxAsset));
    } catch (_) {
      // Ignore audio playback errors if audio device is unavailable
    }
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

    if (_chatHistory[index].isMascot &&
        _chatHistory[index].fullText.isNotEmpty) {
      _playChatBubbleSfx();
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
    if (_isMascotTyping || _showQuizSheet) return;
    if (option.markTopicUsed && _usedTopicIds.contains(option.id)) return;

    setState(() {
      _selectedOptionId = option.id;
    });
  }

  void _sendSelectedOption() {
    if (_isMascotTyping || _showQuizSheet || _selectedOptionId == null) return;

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

  void _openQuizSlideUpSheet() {
    _controller.pauseVideo();
    _quizTypingTimer?.cancel();
    _unlockTimer?.cancel();

    setState(() {
      _showQuizSheet = true;
      _quizLineIndex = 0;
      _quizTypedChars = 0;
      _hasFinalLineFinishedTyping = false;
      _isMulaiUnlocked = false;
      _remainingUnlockSeconds = _unlockDelaySeconds;
    });

    _quizSheetController.forward(from: 0.0);
    _startQuizLineTyping();
  }

  Future<void> _closeQuizSlideUpSheet() async {
    _quizTypingTimer?.cancel();
    _unlockTimer?.cancel();
    await _quizSheetController.reverse();
    if (mounted) {
      setState(() {
        _showQuizSheet = false;
      });
    }
  }

  void _onQuizLineFinishedTyping() {
    final bool isLastLine = _quizLineIndex == _quizDialogues.length - 1;
    if (!isLastLine || _hasFinalLineFinishedTyping || _isMulaiUnlocked) {
      return;
    }

    _hasFinalLineFinishedTyping = true;
    _unlockTimer?.cancel();

    setState(() {
      _remainingUnlockSeconds = _unlockDelaySeconds;
    });

    _unlockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_remainingUnlockSeconds > 1) {
        setState(() {
          _remainingUnlockSeconds--;
        });
      } else {
        timer.cancel();
        setState(() {
          _remainingUnlockSeconds = 0;
          _isMulaiUnlocked = true;
        });
      }
    });
  }

  void _startQuizLineTyping() {
    _quizTypingTimer?.cancel();
    final String fullText = _quizDialogues[_quizLineIndex].fullText;
    if (fullText.isNotEmpty) {
      _playChatBubbleSfx();
    }

    setState(() {
      _quizTypedChars = 0;
    });

    _quizTypingTimer = Timer.periodic(const Duration(milliseconds: 28), (
      timer,
    ) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_quizTypedChars < fullText.length) {
        setState(() {
          _quizTypedChars++;
        });
        if (_quizTypedChars == fullText.length) {
          timer.cancel();
          _onQuizLineFinishedTyping();
        }
      } else {
        timer.cancel();
        _onQuizLineFinishedTyping();
      }
    });
  }

  void _onQuizBubbleTap() {
    final String fullText = _quizDialogues[_quizLineIndex].fullText;
    if (_quizTypedChars < fullText.length) {
      _quizTypingTimer?.cancel();
      setState(() {
        _quizTypedChars = fullText.length;
      });
      _onQuizLineFinishedTyping();
      return;
    }

    if (_quizLineIndex < _quizDialogues.length - 1) {
      setState(() {
        _quizLineIndex++;
      });
      _startQuizLineTyping();
    }
  }

  Future<void> _startQuizGame() async {
    if (!_isMulaiUnlocked) return;
    _quizTypingTimer?.cancel();
    _unlockTimer?.cancel();
    await _quizSheetController.reverse();
    if (!mounted) return;
    setState(() {
      _showQuizSheet = false;
    });
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => KebakaranGamePage(userLevel: widget.userLevel),
      ),
    );
  }

  List<TextSpan> _buildHighlightedSpans(
    String visibleText,
    _BumaQuizLine line,
  ) {
    if (line.boldPhrases.isEmpty || visibleText.isEmpty) {
      return [TextSpan(text: visibleText)];
    }

    final List<TextSpan> spans = [];
    int cursor = 0;

    while (cursor < visibleText.length) {
      int earliestMatchStart = -1;
      String? matchedPhrase;

      for (final phrase in line.boldPhrases) {
        final int idx = visibleText.indexOf(phrase, cursor);
        if (idx != -1 &&
            (earliestMatchStart == -1 || idx < earliestMatchStart)) {
          earliestMatchStart = idx;
          matchedPhrase = phrase;
        }
      }

      if (earliestMatchStart == -1 || matchedPhrase == null) {
        spans.add(TextSpan(text: visibleText.substring(cursor)));
        break;
      }

      if (earliestMatchStart > cursor) {
        spans.add(
          TextSpan(text: visibleText.substring(cursor, earliestMatchStart)),
        );
      }

      spans.add(
        TextSpan(
          text: matchedPhrase,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      );
      cursor = earliestMatchStart + matchedPhrase.length;
    }

    return spans;
  }

  Widget _buildBumaQuizSlideUpSheet() {
    final _BumaQuizLine currentLine = _quizDialogues[_quizLineIndex];
    final String visibleText = currentLine.fullText.substring(
      0,
      _quizTypedChars.clamp(0, currentLine.fullText.length),
    );
    final bool isTypingComplete =
        _quizTypedChars >= currentLine.fullText.length;

    const double textLeftFactor = 0.30;
    const double textRightFactor = 0.13;
    const double textTopFactor = 0.55;
    const double textBottomFactor = 0.25;

    const double bumaTopFactor = 0.47;
    const double bumaRightFactor = 0.14;

    return SlideTransition(
      position: _quizSheetSlideAnim,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: FractionallySizedBox(
          heightFactor: 0.46,
          widthFactor: 1.0,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
            decoration: const BoxDecoration(
              color: Color(0xFFBDF7FF),
              borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 16,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E88E5),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: _onQuizBubbleTap,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final double w = constraints.maxWidth;
                        final double h = constraints.maxHeight;

                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              _bumaSheetAsset,
                              fit: BoxFit.contain,
                              alignment: Alignment.center,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                    Icons.public_rounded,
                                    color: Color(0xFF1E88E5),
                                    size: 64,
                                  ),
                            ),
                            Positioned(
                              top: h * bumaTopFactor,
                              right: w * bumaRightFactor,
                              child: const Text(
                                'Buma',
                                style: TextStyle(
                                  fontFamily: 'Titan One',
                                  fontSize: 13,
                                  color: Color(0xFF146399),
                                  height: 1.0,
                                ),
                              ),
                            ),
                            Positioned(
                              left: w * textLeftFactor,
                              right: w * textRightFactor,
                              top: h * textTopFactor,
                              bottom: h * textBottomFactor,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.topLeft,
                                      child: RichText(
                                        overflow: TextOverflow.visible,
                                        text: TextSpan(
                                          style: const TextStyle(
                                            fontFamily: 'Mona Sans',
                                            fontSize: 12.5,
                                            height: 1.28,
                                            color: Color(0xFF1A1A1A),
                                          ),
                                          children: _buildHighlightedSpans(
                                            visibleText,
                                            currentLine,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (currentLine.showContinuePrompt)
                                    Align(
                                      alignment: Alignment.bottomRight,
                                      child: Transform.translate(
                                        offset: const Offset(
                                          13,
                                          0,
                                        ), // + moves right, - moves left
                                        child: AnimatedOpacity(
                                          opacity: isTypingComplete
                                              ? 1.0
                                              : 0.45,
                                          duration: const Duration(
                                            milliseconds: 180,
                                          ),
                                          child: const Text(
                                            'Klik untuk lanjut..',
                                            style: TextStyle(
                                              fontFamily: 'Mona Sans',
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      GestureDetector(
                        onTap: _isMulaiUnlocked ? _startQuizGame : null,
                        child: AnimatedOpacity(
                          opacity: _isMulaiUnlocked ? 1.0 : 0.65,
                          duration: const Duration(milliseconds: 200),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 54,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: _isMulaiUnlocked
                                  ? const Color(0xFFFFDE33)
                                  : const Color(0xFFB8C4CC),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: _isMulaiUnlocked
                                  ? const [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 6,
                                        offset: Offset(0, 3),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Text(
                              'Mulai',
                              style: TextStyle(
                                fontFamily: 'Titan One',
                                fontSize: 22,
                                color: _isMulaiUnlocked
                                    ? const Color(0xFF146399)
                                    : const Color(0xFF6B7780),
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 44,
                        child: Container(
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _isMulaiUnlocked
                                ? const Color(0xFF67C8FF)
                                : const Color(0xFF9EB0BC),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                          child: Text(
                            _isMulaiUnlocked
                                ? '$_totalQuizQuestions'
                                : '$_remainingUnlockSeconds',
                            style: const TextStyle(
                              fontFamily: 'Titan One',
                              fontSize: 16,
                              color: Colors.white,
                              height: 1.0,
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = _currentOptions;
    final bool canSend =
        !_isMascotTyping &&
        !_showQuizSheet &&
        _selectedOptionId != null &&
        options.any(
          (o) =>
              o.id == _selectedOptionId &&
              !(o.markTopicUsed && _usedTopicIds.contains(o.id)),
        );

    return Scaffold(
      body: Stack(
        children: [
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
              bottom: false,
              child: Column(
                children: [
                  const SizedBox(height: 10),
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
                                      'Kebakaran',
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
                                            : _buildUserBubble(
                                                entry.displayText,
                                              ),
                                      if (!_isMascotTyping &&
                                          options.isNotEmpty)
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
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: -1,
                          child: SafeArea(
                            top: false,
                            bottom: true,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                22,
                                18,
                                22,
                                14,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 56,
                                      child: ElevatedButton(
                                        onPressed: _openQuizSlideUpSheet,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFFADA32,
                                          ),
                                          elevation: 4,
                                          shadowColor: Colors.black26,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              28,
                                            ),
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
                                        placeholderBuilder: (context) =>
                                            const Icon(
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
          if (_showQuizSheet) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: _closeQuizSlideUpSheet,
                child: Container(color: Colors.black.withValues(alpha: 0.25)),
              ),
            ),
            _buildBumaQuizSlideUpSheet(),
          ],
        ],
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
