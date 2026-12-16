import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/pattern_model.dart';
import 'stress_face.dart';

class StressChartWidget extends StatelessWidget {
  final List<ChartPointModel> points;
  const StressChartWidget({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'Belum ada data grafik.',
            style: TextStyle(color: PekaColors.cokelatTeks, fontSize: 12),
          ),
        ),
      );
    }

    final firstLabel = points.first.label;
    final midLabel = points[points.length ~/ 2].label;
    final lastLabel = points.last.label;

    return Column(
      children: [
        SizedBox(
          height: 150,
          child: Row(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  5,
                  (i) => StressFace(level: 5 - i, size: 22),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _StressLinePainter(points: points),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 30),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                firstLabel,
                style: const TextStyle(
                  fontSize: 10,
                  color: PekaColors.cokelatTeks,
                ),
              ),
              if (points.length > 2)
                Text(
                  midLabel,
                  style: const TextStyle(
                    fontSize: 10,
                    color: PekaColors.cokelatTeks,
                  ),
                ),
              if (points.length > 1)
                Text(
                  lastLabel,
                  style: const TextStyle(
                    fontSize: 10,
                    color: PekaColors.cokelatTeks,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StressLinePainter extends CustomPainter {
  final List<ChartPointModel> points;
  _StressLinePainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = PekaColors.garis
      ..strokeWidth = 1;

    for (int i = 0; i < 5; i++) {
      final y = (size.height - 20) * (i / 4) + 10;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (points.isEmpty) return;

    final coords = <Offset>[];
    final count = points.length;
    for (int i = 0; i < count; i++) {
      final x = count == 1
          ? size.width / 2
          : 8 + (size.width - 16) * (i / (count - 1));
      final normalized = (5 - points[i].stressLevel) / 4;
      final y = (size.height - 20) * normalized + 10;
      coords.add(Offset(x, y));
    }

    final linePaint = Paint()
      ..color = PekaColors.cokelat
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    if (coords.length > 1) {
      final path = Path()..moveTo(coords.first.dx, coords.first.dy);
      for (int i = 1; i < coords.length; i++) {
        path.lineTo(coords[i].dx, coords[i].dy);
      }
      canvas.drawPath(path, linePaint);
    }

    final dotPaint = Paint()..color = PekaColors.cokelat;
    final diamondPaint = Paint()..color = PekaColors.merahMuda;

    for (int i = 0; i < points.length; i++) {
      final c = coords[i];
      if (points[i].hasComplaint) {
        const r = 5.5;
        final diamond = Path()
          ..moveTo(c.dx, c.dy - r)
          ..lineTo(c.dx + r, c.dy)
          ..lineTo(c.dx, c.dy + r)
          ..lineTo(c.dx - r, c.dy)
          ..close();
        canvas.drawPath(diamond, diamondPaint);
      } else {
        canvas.drawCircle(c, 3.2, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StressLinePainter oldDelegate) =>
      oldDelegate.points != points;
}
