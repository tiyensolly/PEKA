import 'package:flutter/material.dart';

class StressInfo {
  static String label(int level) {
    switch (level) {
      case 1:
        return 'Sangat tenang';
      case 2:
        return 'Tenang';
      case 3:
        return 'Biasa';
      case 4:
        return 'Tertekan';
      case 5:
        return 'Sangat tertekan';
      default:
        return 'Biasa';
    }
  }
}

class StressFace extends StatelessWidget {
  final int level;
  final double size;

  const StressFace({super.key, required this.level, this.size = 42});

  @override
  Widget build(BuildContext context) {
    final safeLevel = level.clamp(1, 5);
    return Image.asset(
      'assets/images/stress_$safeLevel.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
