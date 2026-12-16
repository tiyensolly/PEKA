import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/auth_storage.dart';
import '../widgets/peka_mascot.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(seconds: 2));
    final token = await AuthStorage.getToken();
    if (!mounted) return;

    if (token != null && token.isNotEmpty) {
      try {
        await ApiService.getProfile();
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/home');
        return;
      } catch (_) {
        await AuthStorage.clearToken();
      }
    }

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/auth');
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: PekaColors.krim,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PekaMascot(size: 160),
            SizedBox(height: 16),
            PekaLogoText(fontSize: 34),
          ],
        ),
      ),
    );
  }
}
