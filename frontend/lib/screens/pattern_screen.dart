import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/pattern_model.dart';
import '../services/api_service.dart';
import '../widgets/peka_mascot.dart';
import '../widgets/stress_chart.dart';
import '../widgets/stress_face.dart';

class PatternScreen extends StatefulWidget {
  const PatternScreen({super.key});

  @override
  State<PatternScreen> createState() => PatternScreenState();
}

class PatternScreenState extends State<PatternScreen> {
  PatternModel? _pattern;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadPattern();
  }

  Future<void> loadPattern() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.getPatterns();
      if (mounted) setState(() => _pattern = res);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: PekaColors.cokelat),
      );
    }
    final p = _pattern;
    if (p == null) {
      return const Center(child: Text('Gagal memuat data pola.'));
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: loadPattern,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
          children: [
            Row(
              children: [
                const PekaMascot(size: 40),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PekaLogoText(fontSize: 18),
                    Text(
                      'Dari ${p.totalLogs} catatan terakhir',
                      style: const TextStyle(
                        fontSize: 12,
                        color: PekaColors.cokelatTeks,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (p.showAlert) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: PekaColors.kuning,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: PekaColors.garis),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.alertTitle,
                      style: const TextStyle(
                        color: PekaColors.merahMudaTeks,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.alertMessage,
                      style: const TextStyle(
                        fontSize: 12,
                        color: PekaColors.cokelat,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            _PatternCard(
              title: 'Grafik stres',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  StressChartWidget(points: p.chartPoints),
                  const SizedBox(height: 10),
                  const Text(
                    'Garis: tingkat stres, Belah ketupat pink: hari dengan keluhan lambung',
                    style: TextStyle(
                      fontSize: 11,
                      color: PekaColors.cokelatTeks,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PatternCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _PatternCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PekaColors.beige,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: PekaColors.cokelat,
            ),
          ),
          child,
        ],
      ),
    );
  }
}
