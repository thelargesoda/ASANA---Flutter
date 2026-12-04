import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';
import 'main_wrapper.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleGuestLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('logged_user_name', 'Asana');
    await prefs.setInt('logged_user_level', 1);
    await prefs.setInt('total_stars', 0);
    await prefs.remove('logged_user_gender');

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const MainWrapper(userName: 'Asana', userLevel: 1),
      ),
    );
  }

  void _handleLogin() async {
    final String enteredName = _nameController.text.trim();
    final String enteredPassword = _passwordController.text.trim();

    if (enteredName.isEmpty || enteredPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan Kata Sandi wajib diisi!')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final result = await ApiService.login(
      nama: enteredName,
      password: enteredPassword,
    );

    setState(() {
      _isLoading = false;
    });

    if (!mounted) return;

    if (result['status'] == 'success') {
      final userData = result['user'];
      final String verifiedUserName = userData['nama'] ?? enteredName;
      final String userGender = (userData['gender'] ?? userData['Gender'] ?? '')
          .toString()
          .trim();

      // Safely check both 'user_level' and 'level' keys to prevent resetting to 1
      final int userLevel =
          int.tryParse(
            (userData['user_level'] ?? userData['level'] ?? '1').toString(),
          ) ??
          1;

      final int totalStars =
          int.tryParse((userData['total_stars'] ?? '0').toString()) ?? 0;

      // Save persistent session locally with absolute accuracy
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('logged_user_name', verifiedUserName);
      await prefs.setInt('logged_user_level', userLevel);
      await prefs.setInt('total_stars', totalStars);
      if (userGender.isNotEmpty) {
        await prefs.setString('logged_user_gender', userGender);
      } else {
        await prefs.remove('logged_user_gender');
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MainWrapper(
            userName: verifiedUserName,
            userLevel: userLevel,
            userGender: userGender.isNotEmpty ? userGender : null,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Akun tidak ditemukan!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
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
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: keyboardHeight),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top,
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const SizedBox(height: 120),

                    // Top "Masuk" Title with soft drop shadow matching the design
                    const Text(
                      'Masuk',
                      style: TextStyle(
                        fontFamily: 'Titan One',
                        fontSize: 56,
                        color: Color(0xFFFADA32),
                        shadows: [
                          Shadow(
                            offset: Offset(0, 5),
                            blurRadius: 10,
                            color: Colors.black54,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Middle Input Card
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 38),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 24,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFB0F9FD),
                          borderRadius: BorderRadius.circular(36),
                          border: Border.all(
                            color: const Color(0xFF1988D9),
                            width: 3.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.28),
                              blurRadius: 10,
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: TextField(
                                controller: _nameController,
                                style: const TextStyle(
                                  fontFamily: 'Titan One',
                                  fontSize: 18,
                                  color: Colors.black,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Nama',
                                  hintStyle: TextStyle(
                                    fontFamily: 'Titan One',
                                    fontSize: 18,
                                    color: Color(0xFFA6A6A6),
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 22,
                                    vertical: 15,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: TextField(
                                controller: _passwordController,
                                obscureText: true,
                                style: const TextStyle(
                                  fontFamily: 'Titan One',
                                  fontSize: 18,
                                  color: Colors.black,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Kata Sandi',
                                  hintStyle: TextStyle(
                                    fontFamily: 'Titan One',
                                    fontSize: 18,
                                    color: Color(0xFFA6A6A6),
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 22,
                                    vertical: 15,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Side-by-side "Tamu" & "Daftar" Buttons
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 38),
                      child: Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 40,
                              child: ElevatedButton(
                                onPressed: _isLoading
                                    ? null
                                    : _handleGuestLogin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  disabledBackgroundColor: Colors.white,
                                  elevation: 4,
                                  shadowColor: Colors.black26,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    side: const BorderSide(
                                      color: Color(0xFF9F9C9C),
                                      width: 3,
                                    ),
                                  ),
                                ),
                                child: const Text(
                                  'Tamu',
                                  style: TextStyle(
                                    fontFamily: 'Titan One',
                                    fontSize: 16,
                                    color: Color(0xFF9F9C9C),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 40,
                              child: ElevatedButton(
                                onPressed: _isLoading
                                    ? null
                                    : () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const RegisterPage(),
                                          ),
                                        );
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF20A3FD),
                                  disabledBackgroundColor: const Color(
                                    0xFF20A3FD,
                                  ),
                                  elevation: 4,
                                  shadowColor: Colors.black26,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                    side: const BorderSide(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                  ),
                                ),
                                child: const Text(
                                  'Daftar',
                                  style: TextStyle(
                                    fontFamily: 'Titan One',
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),
                    const SizedBox(height: 20),

                    // Bottom Rounded Sheet with Yellow "Lanjut" Button
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(
                        34,
                        22,
                        34,
                        22 + MediaQuery.of(context).padding.bottom,
                      ),
                      decoration: const BoxDecoration(
                        color: Color(0xFFB0F9FD),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(36),
                        ),
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFADA32),
                            disabledBackgroundColor: const Color(0xFFFADA32),
                            elevation: 4,
                            shadowColor: Colors.black26,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                              side: const BorderSide(
                                color: Colors.white,
                                width: 3.5,
                              ),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF146399),
                                    strokeWidth: 3,
                                  ),
                                )
                              : const Text(
                                  'Lanjut',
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
          ),
        ),
      ),
    );
  }
}
