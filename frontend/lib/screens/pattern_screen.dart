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
            _PatternCard(
              title: 'Hitungan stres',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),
                  const Text(
                    'Jumlah hari tiap tingkat',
                    style: TextStyle(
                      fontSize: 11,
                      color: PekaColors.cokelatTeks,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Builder(
                    builder: (_) {
                      final maxCount = p.stressCounts.values.fold<int>(
                        1,
                        (prev, elem) => elem > prev ? elem : prev,
                      );
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(5, (i) {
                          final level = i + 1;
                          final count = p.stressCounts[level] ?? 0;
                          final barHeight = count == 0
                              ? 4.0
                              : (count / maxCount) * 65.0;
                          return Expanded(
                            child: Column(
                              children: [
                                Text(
                                  '$count',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: PekaColors.cokelatTeks,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  width: 26,
                                  height: barHeight,
                                  decoration: BoxDecoration(
                                    color: level == 5
                                        ? PekaColors.merahMuda
                                        : PekaColors.cokelat,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                StressFace(level: level, size: 28),
                              ],
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ],
              ),
            ),
            _PatternCard(
              title: 'Stres dan keluhan',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  _PercentRow(
                    label: 'Stres tinggi',
                    percent: p.highStressPct,
                    color: PekaColors.merahMuda,
                  ),
                  const SizedBox(height: 8),
                  _PercentRow(
                    label: 'Hari lainnya',
                    percent: p.otherDaysPct,
                    color: PekaColors.cokelat,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Persentase hari yang ada keluhan lambung',
                    style: TextStyle(
                      fontSize: 11,
                      color: PekaColors.cokelatTeks,
                    ),
                  ),
                ],
              ),
            ),
            _PatternCard(
              title: 'Makan dan keluhan',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  _PercentRow(
                    label: 'Makan lengkap',
                    percent: p.completeMealPct,
                    color: PekaColors.cokelat,
                  ),
                  const SizedBox(height: 8),
                  _PercentRow(
                    label: 'Ada yang terlewat',
                    percent: p.missedMealPct,
                    color: PekaColors.merahMuda,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${p.completeDaysCount} hari makan lengkap (sarapan, makan siang, makan malam), ${p.mealComplaintDaysCount} hari yang ada keluhan lambung.',
                    style: const TextStyle(
                      fontSize: 11,
                      color: PekaColors.cokelatTeks,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            _PatternCard(
              title: 'Waktu makan yang terlewat',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 2),
                  Text(
                    'Pada ${p.missedComplaintDaysCount} hari yang ada keluhan',
                    style: const TextStyle(
                      fontSize: 11,
                      color: PekaColors.cokelatTeks,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _PercentRow(
                    label: 'Sarapan',
                    percent: p.missedSarapanPct,
                    color: PekaColors.merahMuda,
                    showPercentText: false,
                  ),
                  const SizedBox(height: 8),
                  _PercentRow(
                    label: 'Makan siang',
                    percent: p.missedMakanSiangPct,
                    color: PekaColors.merahMuda,
                    showPercentText: false,
                  ),
                  const SizedBox(height: 8),
                  _PercentRow(
                    label: 'Makan malam',
                    percent: p.missedMakanMalamPct,
                    color: PekaColors.merahMuda,
                    showPercentText: false,
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                'Ini hubungan, bukan sebab-akibat, dan bukan diagnosis medis',
                style: TextStyle(fontSize: 11, color: PekaColors.cokelatTeks),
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

class _PercentRow extends StatelessWidget {
  final String label;
  final int percent;
  final Color color;
  final bool showPercentText;

  const _PercentRow({
    required this.label,
    required this.percent,
    required this.color,
    this.showPercentText = true,
  });

  @override
  Widget build(BuildContext context) {
    final factor = (percent.clamp(0, 100)) / 100.0;
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: PekaColors.cokelatTeks),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => Align(
              alignment: Alignment.centerLeft,
              child: Container(
                height: 8,
                width: (constraints.maxWidth * factor).clamp(
                  8.0,
                  constraints.maxWidth,
                ),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        if (showPercentText) ...[
          const SizedBox(width: 8),
          Text(
            '$percent%',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: PekaColors.cokelat,
            ),
          ),
        ],
      ],
    );
  }
}
