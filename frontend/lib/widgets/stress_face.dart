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

  double _scaleFor(int lvl) {
    switch (lvl) {
      case 1:
        return 1.25;
      case 2:
        return 2.45; // diperbesar agar sejajar dengan wajah lainnya
      case 3:
        return 1.15;
      case 4:
        return 1.15;
      case 5:
        return 1.30;
      default:
        return 1.15;
    }
  }

  @override
  Widget build(BuildContext context) {
    final safeLevel = level.clamp(1, 5);
    return SizedBox(
      width: size,
      height: size,
      child: ClipRect(
        child: Transform.scale(
          scale: _scaleFor(safeLevel),
          child: Image.asset(
            'assets/images/stress_$safeLevel.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
