import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../widgets/bottom_nav.dart';
import 'home_screen.dart';
import 'pattern_screen.dart';
import 'profile_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _index = 0;

  final _homeKey = GlobalKey<HomeScreenState>();
  final _patternKey = GlobalKey<PatternScreenState>();
  final _profileKey = GlobalKey<ProfileScreenState>();

  void _refreshActiveTab(int index) {
    if (index == 0) _homeKey.currentState?.loadLogs();
    if (index == 1) _patternKey.currentState?.loadPattern();
    if (index == 2) _profileKey.currentState?.loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PekaColors.krim,
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(key: _homeKey),
          PatternScreen(key: _patternKey),
          ProfileScreen(key: _profileKey),
        ],
      ),
      bottomNavigationBar: PekaBottomNav(
        currentIndex: _index,
        onTapTab: (newIndex) {
          setState(() => _index = newIndex);
          _refreshActiveTab(newIndex);
        },
        onAddPressed: () async {
          await Navigator.pushNamed(context, '/stress-picker');
          _refreshActiveTab(_index);
        },
      ),
    );
  }
}
