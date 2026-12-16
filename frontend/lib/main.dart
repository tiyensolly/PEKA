import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';

void main() {
  runApp(const PekaApp());
}

class PekaApp extends StatelessWidget {
  const PekaApp({super.key});

  // Ukuran layar acuan desain Figma (Android Compact).
  static const double lebarHp = 412;
  static const double tinggiHp = 917;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PEKA',
      debugShowCheckedModeBanner: false, // menyembunyikan pita DEBUG
      theme: AppTheme.terang,
      // Di layar lebar (Chrome di laptop), aplikasi ditampilkan dalam bingkai
      // seukuran HP. Di HP asli, ukurannya sudah lebih kecil sehingga tidak berubah.
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, batas) {
            final lebar = batas.maxWidth < lebarHp ? batas.maxWidth : lebarHp;
            final tinggi =
                batas.maxHeight < tinggiHp ? batas.maxHeight : tinggiHp;
            return ColoredBox(
              color: const Color(0xFFE8E2D6),
              child: Center(
                child: MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(size: Size(lebar, tinggi)),
                  child: SizedBox(
                    width: lebar,
                    height: tinggi,
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            );
          },
        );
      },
      home: const HalamanSementara(),
    );
  }
}

/// Halaman sementara untuk memastikan tema dan font berjalan.
/// Nanti diganti dengan splash dan layar masuk.
class HalamanSementara extends StatelessWidget {
  const HalamanSementara({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text.rich(
              const TextSpan(
                children: [
                  TextSpan(text: 'Peka'),
                  TextSpan(
                    text: '.',
                    style: TextStyle(color: PekaColors.merahMuda),
                  ),
                ],
              ),
              style: AppTheme.logo(),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pantau emosi dan keluhan pencernaan',
              style: TextStyle(color: PekaColors.cokelatTeks),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 220,
              child: FilledButton(
                onPressed: () {},
                child: const Text('Tes tombol'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}