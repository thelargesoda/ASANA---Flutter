import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'about.dart';
import 'homepage.dart';
import 'materi_option.dart';
import 'navbar.dart';

class MainWrapper extends StatefulWidget {
  final String? userName;
  final int? userLevel;
  final int initialIndex;

  const MainWrapper({
    super.key,
    this.userName,
    this.userLevel,
    this.initialIndex = 0,
  });

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  late int _selectedIndex;
  int _userLevel = 1;
  String _userName = 'Asana';
  bool _isLoadingSession = true;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();

    // SAFETY NET: If parameters are empty, fallback to local storage session instead of hardcoded defaults
    final resolvedName =
        widget.userName ?? prefs.getString('logged_user_name') ?? 'Asana';
    final resolvedLevel =
        widget.userLevel ?? prefs.getInt('logged_user_level') ?? 1;

    // Ensure session is always persistently stored and synchronized
    await prefs.setString('logged_user_name', resolvedName);
    await prefs.setInt('logged_user_level', resolvedLevel);

    setState(() {
      _userName = resolvedName;
      _userLevel = resolvedLevel;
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
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: _selectedIndex, children: pages),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CustomTopNavBar(userName: _userName, userLevel: _userLevel),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomBottomNavBar(
              activeIndex: _selectedIndex,
              onTabSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
