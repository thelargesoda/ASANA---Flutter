import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'about.dart';
import 'about_real.dart';
import 'hadiah_page.dart';
import 'homepage.dart';
import 'materi_option.dart';
import 'navbar.dart';

class MainWrapper extends StatefulWidget {
  final String? userName;
  final int? userLevel;
  final String? userGender;
  final int initialIndex;

  const MainWrapper({
    super.key,
    this.userName,
    this.userLevel,
    this.userGender,
    this.initialIndex = 0,
  });

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  late int _selectedIndex;
  int _userLevel = 1;
  String _userName = 'Asana';
  String? _userGender;
  bool _isLoadingSession = true;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, 3);
    _userGender = widget.userGender;
    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();

    // SAFETY NET: If parameters are empty, fallback to local storage session instead of hardcoded defaults
    final resolvedName =
        widget.userName ?? prefs.getString('logged_user_name') ?? 'Asana';
    final resolvedLevel =
        widget.userLevel ?? prefs.getInt('logged_user_level') ?? 1;
    final String? resolvedGender =
        (widget.userGender != null && widget.userGender!.trim().isNotEmpty)
        ? widget.userGender!.trim()
        : prefs.getString('logged_user_gender');

    // Ensure session is always persistently stored and synchronized
    await prefs.setString('logged_user_name', resolvedName);
    await prefs.setInt('logged_user_level', resolvedLevel);
    if (resolvedGender != null && resolvedGender.isNotEmpty) {
      await prefs.setString('logged_user_gender', resolvedGender);
    }

    if (!mounted) return;
    setState(() {
      _userName = resolvedName;
      _userLevel = resolvedLevel;
      _userGender = (resolvedGender != null && resolvedGender.isNotEmpty)
          ? resolvedGender
          : null;
      _isLoadingSession = false;
    });
  }

  @override
  void didUpdateWidget(covariant MainWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.userLevel != null && widget.userLevel != _userLevel) {
      setState(() {
        _userLevel = widget.userLevel!;
      });
    }
    if (widget.userName != null && widget.userName != _userName) {
      setState(() {
        _userName = widget.userName!;
      });
    }
    if (widget.userGender != oldWidget.userGender) {
      setState(() {
        final String? trimmed = widget.userGender?.trim();
        _userGender = (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
      });
    }
  }

  Future<void> _openHadiahFromAbout() async {
    final int? selectedTab = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            HadiahPage(userName: _userName, userLevel: _userLevel),
      ),
    );

    if (!mounted || selectedTab == null) return;
    setState(() {
      _selectedIndex = selectedTab.clamp(0, 3);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingSession) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final List<Widget> pages = [
      HomePage(
        userLevel: _userLevel,
        userName: _userName,
        onMateriPressed: () {
          setState(() {
            _selectedIndex = 1;
          });
        },
      ),
      MateriOptionPage(userLevel: _userLevel, userName: _userName),
      AboutPage(
        currentLevel: _userLevel,
        userName: _userName,
        onLevelChanged: (newLevel) async {
          setState(() {
            _userLevel = newLevel;
          });
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt('logged_user_level', newLevel);
        },
        onOpenHadiah: _openHadiahFromAbout,
      ),
      AboutRealPage(userLevel: _userLevel, userName: _userName),
    ];

    final int safeIndex = _selectedIndex.clamp(0, pages.length - 1);

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: safeIndex, children: pages),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CustomTopNavBar(
              userName: _userName,
              userLevel: _userLevel,
              userGender: _userGender,
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomBottomNavBar(
              activeIndex: safeIndex,
              onTabSelected: (index) {
                setState(() {
                  _selectedIndex = index.clamp(0, pages.length - 1);
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
