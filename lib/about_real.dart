import 'package:flutter/material.dart';

class AboutRealPage extends StatefulWidget {
  final int userLevel;
  final String userName;

  const AboutRealPage({super.key, this.userLevel = 1, this.userName = 'Asana'});

  @override
  State<AboutRealPage> createState() => _AboutRealPageState();
}

class _AboutRealPageState extends State<AboutRealPage> {
  // Set to true temporarily if you want to visually inspect the tap zones.
  static const bool _showDebugHitboxes = false;

  // Fallback aspect ratio (width / height) before the image dimensions resolve.
  static const double _fallbackAspectRatio = 0.275;

  double? _imageAspectRatio;
  int? _selectedMemberIndex;
  ImageStream? _imageStream;
  ImageStreamListener? _imageListener;

  // Role bullets mapped from left to right:
  // [0] Dafa Raihan Azhar (left - Desainer UI & Aset Visual)
  // [1] Andhika Pandya W (center - Pengembang Web & Fitur)
  // [2] Irvan Rizqi Lase (right - Penyusun Materi & Media)
  // [3] Agus Juhana, S.Pd., M.T. (bottom - Dosen Pembimbing)
  static const List<List<String>> _memberRoleBullets = [
    [
      'Merancang UI aplikasi ramah anak',
      'Menyusun kuis evaluasi siswa',
      'Membuat Aset visual interaktif',
    ],
    [
      'Programmer Project',
      'Ilustrator & Animator mascot BUMA',
      'Pembuat illustrasi logo',
    ],
    ['Menyusun materi edukasi kebencanaan.', 'Membuat poster Asana'],
    [
      'Dosen Pembimbing',
      'MK Produksi Multimedia Interaktif Pembelajaran',
      'Program Studi Pendidikan Multimedia',
    ],
  ];

  // Normalized (0.0 - 1.0) hitboxes over the 4 people:
  static const List<Rect> _personHitboxes = [
    Rect.fromLTWH(0.05, 0.455, 0.28, 0.085),
    Rect.fromLTWH(0.36, 0.440, 0.28, 0.095),
    Rect.fromLTWH(0.67, 0.455, 0.28, 0.085),
    Rect.fromLTWH(0.30, 0.595, 0.40, 0.125),
  ];

  @override
  void initState() {
    super.initState();
    _resolveImageAspectRatio();
  }

  void _resolveImageAspectRatio() {
    const ImageProvider provider = AssetImage('assets/About12.png');
    final ImageStream stream = provider.resolve(ImageConfiguration.empty);
    final ImageStreamListener listener = ImageStreamListener((
      ImageInfo info,
      bool _,
    ) {
      final int w = info.image.width;
      final int h = info.image.height;
      if (mounted && w > 0 && h > 0) {
        setState(() {
          _imageAspectRatio = w / h;
        });
      }
    });

    _imageStream = stream;
    _imageListener = listener;
    stream.addListener(listener);
  }

  @override
  void dispose() {
    if (_imageStream != null && _imageListener != null) {
      _imageStream!.removeListener(_imageListener!);
    }
    super.dispose();
  }

  void _openMemberBox(int index) {
    setState(() {
      _selectedMemberIndex = index;
    });
  }

  void _closeMemberBox() {
    setState(() {
      _selectedMemberIndex = null;
    });
  }

  Widget _buildRoleInfoBox(List<String> bullets) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        color: const Color(0xFFB0F9FD),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: const Color(0xFF0E7AE2), width: 3.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: bullets.map((item) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 11,
                  height: 11,
                  margin: const EdgeInsets.only(top: 5, right: 14),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFADA32),
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontFamily: 'Mona Sans',
                      fontWeight: FontWeight.w700,
                      fontSize: 16.5,
                      height: 1.25,
                      color: Color(0xFF146399),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double aspectRatio = _imageAspectRatio ?? _fallbackAspectRatio;

    return Scaffold(
      backgroundColor: const Color(0xFF1B93F5),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double contentWidth = constraints.maxWidth;
                final double contentHeight = contentWidth / aspectRatio;

                return SizedBox(
                  width: contentWidth,
                  height: contentHeight,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          'assets/About12.png',
                          fit: BoxFit.fill,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                color: const Color(0xFF1B93F5),
                                alignment: Alignment.center,
                                child: const Text(
                                  'Gagal memuat assets/About12.png',
                                  style: TextStyle(
                                    fontFamily: 'Titan One',
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                        ),
                      ),
                      ...List.generate(_personHitboxes.length, (index) {
                        final Rect box = _personHitboxes[index];
                        return Positioned(
                          left: box.left * contentWidth,
                          top: box.top * contentHeight,
                          width: box.width * contentWidth,
                          height: box.height * contentHeight,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () => _openMemberBox(index),
                            child: Container(
                              decoration: _showDebugHitboxes
                                  ? BoxDecoration(
                                      color: Colors.red.withValues(alpha: 0.25),
                                      border: Border.all(
                                        color: Colors.yellow,
                                        width: 2,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        );
                      }),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: SafeArea(
                          bottom: false,
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Material(
                                color: Colors.black.withValues(alpha: 0.25),
                                shape: const CircleBorder(),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.arrow_back_rounded,
                                    color: Colors.white,
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (_selectedMemberIndex != null)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _closeMemberBox,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.45),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Center(
                    child: GestureDetector(
                      onTap: () {},
                      child: _buildRoleInfoBox(
                        _memberRoleBullets[_selectedMemberIndex!],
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
