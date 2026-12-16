import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class PekaLogoText extends StatelessWidget {
  final double fontSize;
  const PekaLogoText({super.key, this.fontSize = 32});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      const TextSpan(
        children: [
          TextSpan(text: 'Peka'),
          TextSpan(
            text: '.',
            style: TextStyle(color: PekaColors.merahMudaTeks),
          ),
        ],
      ),
      style: AppTheme.logo(fontSize: fontSize),
    );
  }
}

class PekaMascot extends StatelessWidget {
  final double size;
  const PekaMascot({super.key, this.size = 150});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/mascot.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
