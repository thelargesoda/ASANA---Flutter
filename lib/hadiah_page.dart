import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'navbar.dart';

class HadiahPage extends StatefulWidget {
  final String userName;
  final int userLevel;
  final ValueChanged<int>? onNavTabSelected;

  const HadiahPage({
    super.key,
    this.userName = 'Asana',
    this.userLevel = 4,
    this.onNavTabSelected,
  });

  @override
  State<HadiahPage> createState() => _HadiahPageState();
}

class _HadiahPageState extends State<HadiahPage> {
  static const Color _navyAccent = Color(0xFF146399);
  static const String _titleStarAsset = 'assets/icon/StarsMiddle16x.png';

  final GlobalKey _modalCertificateKey = GlobalKey();
  String _resolvedName = 'Asana';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _resolvedName = widget.userName;
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('logged_user_name');
    if (!mounted) return;
    if (savedName != null && savedName.trim().isNotEmpty) {
      setState(() {
        _resolvedName = savedName.trim();
      });
    }
  }

  void _handleNavTabSelected(int index) {
    if (widget.onNavTabSelected != null) {
      widget.onNavTabSelected!(index);
      return;
    }

    if (Navigator.canPop(context)) {
      Navigator.pop(context, index);
    }
  }

  Widget _buildTitleStar() {
    return SizedBox(
      width: 38,
      height: 38,
      child: Image.asset(
        _titleStarAsset,
        width: 38,
        height: 38,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.none,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.star_rounded, size: 30, color: Color(0xFFFADA32)),
      ),
    );
  }

  Widget _buildCertificateArtwork({required double aspectRatio}) {
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;
          final double height = constraints.maxHeight;

          // Slightly higher Y position right below "Diberikan Kepada :"
          final double nameTop = height * 0.378;
          final double nameFontSize = (width * 0.048).clamp(13.0, 34.0);

          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/SertifikatTemplate.png',
                fit: BoxFit.fill,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.white,
                  alignment: Alignment.center,
                  child: const Text(
                    'SertifikatTemplate.png tidak ditemukan',
                    style: TextStyle(color: Colors.black87),
                  ),
                ),
              ),
              Positioned(
                top: nameTop,
                left: width * 0.22,
                right: width * 0.22,
                child: Text(
                  _resolvedName.toUpperCase(),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Titan One',
                    fontSize: nameFontSize,
                    color: const Color(0xFF2196F3),
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _downloadCertificateImage(BuildContext dialogContext) async {
    if (_isSaving) return;
    setState(() {
      _isSaving = true;
    });

    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _modalCertificateKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception('Certificate render boundary not ready');
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw Exception('Failed to encode PNG');
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      Directory targetDir;
      if (Platform.isAndroid) {
        final downloadsDir = Directory('/storage/emulated/0/Download');
        targetDir = await downloadsDir.exists()
            ? downloadsDir
            : Directory.systemTemp;
      } else {
        targetDir = Directory.systemTemp;
      }

      final safeName = _resolvedName.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final file = File(
        '${targetDir.path}/Sertifikat_${safeName}_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(pngBytes);

      if (!mounted) return;
      if (dialogContext.mounted) {
        Navigator.of(dialogContext).pop();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sertifikat tersimpan: ${file.path}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengunduh sertifikat: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _openCertificatePreview() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'CertificatePreview',
      barrierColor: Colors.black.withValues(alpha: 0.72),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Material(
              color: Colors.transparent,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RepaintBoundary(
                        key: _modalCertificateKey,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black54,
                                blurRadius: 16,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: _buildCertificateArtwork(aspectRatio: 1.414),
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      SizedBox(
                        width: 240,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _isSaving
                              ? null
                              : () async {
                                  setModalState(() {});
                                  await _downloadCertificateImage(
                                    dialogContext,
                                  );
                                  if (dialogContext.mounted) {
                                    setModalState(() {});
                                  }
                                },
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: _navyAccent,
                                  ),
                                )
                              : const Icon(
                                  Icons.download_rounded,
                                  color: _navyAccent,
                                ),
                          label: Text(
                            _isSaving ? 'Menyimpan...' : 'Unduh Sertifikat',
                            style: const TextStyle(
                              fontFamily: 'Titan One',
                              fontSize: 17,
                              color: _navyAccent,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFADA32),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                              side: const BorderSide(
                                color: Colors.white,
                                width: 3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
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
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/Background_About.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 74, 20, 128),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // CONGRATULATION header with scaled-down StarsMiddle16x on both sides
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildTitleStar(),
                        const SizedBox(width: 8),
                        const Text(
                          'CONGRATULATION',
                          style: TextStyle(
                            fontFamily: 'Titan One',
                            fontSize: 25,
                            color: Colors.white,
                            letterSpacing: 0.6,
                            shadows: [
                              Shadow(
                                color: Colors.black38,
                                offset: Offset(0, 3),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildTitleStar(),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Certificate Container Card
                    GestureDetector(
                      onTap: _openCertificatePreview,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFB0F9FD),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: const Color(0xFF1988D9),
                            width: 3.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: _buildCertificateArtwork(aspectRatio: 1.414),
                        ),
                      ),
                    ),

                    // Extra space between certificate card and Selamat text
                    const SizedBox(height: 34),

                    // Congratulatory message in Mona Sans bold
                    Text(
                      'Selamat $_resolvedName,\nKamu telah berhasil menyelesaikan\nsemua tantangan mitigasi bersama\nBUMA !',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Mona Sans',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        height: 1.35,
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

                    const Spacer(),

                    // KEMBALI BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 56,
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
          ),

          // Persistent bottom navbar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomBottomNavBar(
              activeIndex: 2,
              onTabSelected: _handleNavTabSelected,
            ),
          ),
        ],
      ),
    );
  }
}
