import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../widgets/stress_face.dart';

class StressPickerScreen extends StatelessWidget {
  const StressPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PekaColors.krim,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
          child: Column(
            children: [
              const SizedBox(height: 48),
              const Text(
                'Bagaimana stresmu hari ini?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: PekaColors.cokelat,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ketuk satu wajah untuk lanjut.',
                style: TextStyle(fontSize: 13, color: PekaColors.cokelatTeks),
              ),
              const SizedBox(height: 48),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(5, (idx) {
                  final level = idx + 1;
                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.pushReplacementNamed(
                          context,
                          '/note-form',
                          arguments: {'stressLevel': level},
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 2,
                        ),
                        child: Column(
                          children: [
                            StressFace(level: level, size: 52),
                            const SizedBox(height: 8),
                            Text(
                              '$level\n${StressInfo.label(level)}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                height: 1.3,
                                color: PekaColors.cokelat,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/home');
                },
                child: const Text(
                  'Lewati dulu',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: PekaColors.cokelat,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
