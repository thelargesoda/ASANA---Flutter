import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api_service.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

enum RegisterStatus { idle, loading, success }

class _RegisterPageState extends State<RegisterPage> {
  static const String _manPngAsset = 'assets/Man.png';
  static const String _womanPngAsset = 'assets/Woman.png';

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _kataSandiController = TextEditingController();

  RegisterStatus _status = RegisterStatus.idle;
  String? _selectedGender; // 'Laki-laki' or 'Perempuan'

  void _handleBack() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  void _handleRegister() async {
    final String email = _emailController.text.trim();
    final String nama = _namaController.text.trim();
    final String kataSandi = _kataSandiController.text.trim();

    if (email.isEmpty || nama.isEmpty || kataSandi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua kolom wajib diisi dan tidak boleh kosong!'),
        ),
      );
      return;
    }

    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih ikon Laki-laki atau Perempuan dulu!'),
        ),
      );
      return;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Format email tidak valid (contoh: user@email.com)'),
        ),
      );
      return;
    }

    setState(() {
      _status = RegisterStatus.loading;
    });

    final result = await ApiService.register(
      nama: nama,
      email: email,
      password: kataSandi,
      gender: _selectedGender!,
    );

    if (!mounted) return;

    if (result['status'] == 'success') {
      setState(() {
        _status = RegisterStatus.success;
      });

      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    } else {
      setState(() {
        _status = RegisterStatus.idle;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Registrasi gagal')),
      );
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _namaController.dispose();
    _kataSandiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1AA8FF), Color(0xFF2897FF)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              // Decorative soft clouds matching the reference
              Positioned(
                top: 48,
                left: -28,
                child: _buildDecorativeCloud(width: 120, height: 64),
              ),
              Positioned(
                top: 390,
                right: -24,
                child: _buildDecorativeCloud(width: 110, height: 58),
              ),
              Positioned(
                bottom: 145,
                left: -18,
                child: _buildDecorativeCloud(width: 135, height: 70),
              ),

              // Main content
              Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        26,
                        24,
                        26,
                        20 + bottomInset,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 56),

                          // Title: Daftar
                          const Text(
                            'Daftar',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Titan One',
                              fontSize: 44,
                              color: Color(0xFFFADA32),
                              shadows: [
                                Shadow(
                                  color: Colors.black26,
                                  blurRadius: 6,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                          ),

                          // Same 18px gap between title and card as LoginPage
                          const SizedBox(height: 18),

                          // Center card box
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
                            decoration: BoxDecoration(
                              color: const Color(0xFFBDF7FF),
                              borderRadius: BorderRadius.circular(36),
                              border: Border.all(
                                color: const Color(0xFF3498DB),
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  blurRadius: 12,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: _buildCardContent(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom dock with Lanjut button
                  if (_status == RegisterStatus.idle)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(26, 20, 26, 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFBDF7FF),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(36),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 10,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        top: false,
                        child: SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: ElevatedButton(
                            onPressed: _handleRegister,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFADA32),
                              elevation: 3,
                              shadowColor: Colors.black26,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                                side: const BorderSide(
                                  color: Colors.white,
                                  width: 3.5,
                                ),
                              ),
                            ),
                            child: const Text(
                              'Lanjut',
                              style: TextStyle(
                                fontFamily: 'Titan One',
                                fontSize: 28,
                                color: Color(0xFF146399),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              // Top-left back button placed on top of the Stack so taps aren't blocked
              Positioned(
                top: 10,
                left: 16,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _handleBack,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFBDF7FF),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Color(0xFF146399),
                      size: 20,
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

  Widget _buildDecorativeCloud({
    required double width,
    required double height,
  }) {
    return IgnorePointer(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }

  Widget _buildCardContent() {
    if (_status == RegisterStatus.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 42.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 50,
              height: 50,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1E88E5)),
                strokeWidth: 5,
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Membuat Akun...',
              style: TextStyle(
                fontFamily: 'Titan One',
                fontSize: 20,
                color: Color(0xFF146399),
              ),
            ),
          ],
        ),
      );
    }

    if (_status == RegisterStatus.success) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 42.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF5AFA32),
              size: 64,
            ),
            SizedBox(height: 16),
            Text(
              'Daftar akun berhasil',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Titan One',
                fontSize: 22,
                color: Color(0xFF146399),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildInputField(
          controller: _emailController,
          hintText: 'Email',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),
        _buildInputField(
          controller: _namaController,
          hintText: 'Nama',
          maxLength: 8,
        ),
        const SizedBox(height: 14),
        _buildInputField(
          controller: _kataSandiController,
          hintText: 'Kata Sandi',
          obscureText: true,
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildGenderButton(
              genderValue: 'Laki-laki',
              pngAsset: _manPngAsset,
              selectedFillColor: const Color(0xFF67C8FF),
              fallbackIcon: Icons.face_rounded,
            ),
            const SizedBox(width: 24),
            _buildGenderButton(
              genderValue: 'Perempuan',
              pngAsset: _womanPngAsset,
              selectedFillColor: const Color(0xFFD7F24A),
              fallbackIcon: Icons.face_3_rounded,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    int? maxLength,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        inputFormatters: maxLength != null
            ? [LengthLimitingTextInputFormatter(maxLength)]
            : null,
        style: const TextStyle(
          fontFamily: 'Titan One',
          fontSize: 17,
          color: Color(0xFF1A1A1A),
        ),
        decoration: InputDecoration(
          hintText: hintText,
          counterText: '',
          hintStyle: const TextStyle(
            fontFamily: 'Titan One',
            fontSize: 17,
            color: Color(0xFFAEAEAE),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildGenderButton({
    required String genderValue,
    required String pngAsset,
    required Color selectedFillColor,
    required IconData fallbackIcon,
  }) {
    final bool isSelected = _selectedGender == genderValue;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGender = genderValue;
        });
      },
      child: AnimatedScale(
        scale: isSelected ? 1.08 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 68,
          height: 68,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isSelected ? selectedFillColor : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? Colors.white : const Color(0xFF90CAF9),
              width: isSelected ? 3.5 : 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isSelected ? 0.24 : 0.12),
                blurRadius: isSelected ? 8 : 4,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            pngAsset,
            key: ValueKey('$genderValue-$isSelected'),
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
                Icon(fallbackIcon, size: 36, color: const Color(0xFF146399)),
          ),
        ),
      ),
    );
  }
}
