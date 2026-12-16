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
    WidgetsBinding.instance.addPostFrameCallback((_) => _initAndNavigate());
  }

  Future<void> _initAndNavigate() async {
    await precacheImage(const AssetImage('assets/images/mascot.png'), context);
    final waitSplash = Future.delayed(const Duration(seconds: 2));

    final token = await AuthStorage.getToken();
    bool valid = false;
    if (token != null && token.isNotEmpty) {
      try {
        await ApiService.getProfile().timeout(const Duration(seconds: 4));
        valid = true;
      } catch (_) {
        await AuthStorage.clearToken();
      }
    }

    await waitSplash;
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, valid ? '/home' : '/auth');
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: PekaColors.krim,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PekaMascot(size: 165),
            SizedBox(height: 16),
            PekaLogoText(fontSize: 34),
          ],
        ),
      ),
    );
  }
}
