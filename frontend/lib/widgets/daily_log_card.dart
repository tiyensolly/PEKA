import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_theme.dart';
import '../models/daily_log_model.dart';
import 'stress_face.dart';

class DailyLogCard extends StatelessWidget {
  final DailyLogModel log;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const DailyLogCard({
    super.key,
    required this.log,
    this.onToggleFavorite,
    this.onEdit,
    this.onDelete,
  });

  String _formatDateLabel(String rawDate) {
    try {
      final date = DateTime.parse(rawDate);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final target = DateTime(date.year, date.month, date.day);

      if (target == today) {
        return 'Hari ini, ${DateFormat('d MMM', 'id_ID').format(date)}';
      }
      return DateFormat('EEEE, d MMM', 'id_ID').format(date);
    } catch (_) {
      return rawDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tags = <String>[
      ...log.symptoms,
      if (log.severityLabel != null && !log.symptoms.contains('Tidak ada'))
        log.severityLabel!,
      ...log.triggers,
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PekaColors.beige,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StressFace(level: log.stressLevel, size: 42),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _formatDateLabel(log.logDate),
                          style: const TextStyle(
                            fontSize: 12,
                            color: PekaColors.cokelatTeks,
                          ),
                        ),
                        if (log.isFavorite) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.star_rounded,
                            size: 15,
                            color: Color(0xFFD69E2E),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      'Stres ${log.stressLevel} - ${StressInfo.label(log.stressLevel)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: PekaColors.cokelat,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                color: PekaColors.krim,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                icon: const Icon(Icons.more_vert, color: PekaColors.cokelat),
                onSelected: (val) {
                  if (val == 'fav') onToggleFavorite?.call();
                  if (val == 'edit') onEdit?.call();
                  if (val == 'delete') onDelete?.call();
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'fav',
                    child: Text(
                      log.isFavorite ? 'Hapus dari favorit' : 'Jadikan favorit',
                    ),
                  ),
                  const PopupMenuItem(value: 'edit', child: Text('Ubah')),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Hapus',
                      style: TextStyle(color: PekaColors.bahaya),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: tags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: PekaColors.krim,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: PekaColors.garis),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(
                      fontSize: 11,
                      color: PekaColors.cokelat,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          if (log.note != null && log.note!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              log.note!,
              style: const TextStyle(
                fontSize: 13,
                color: PekaColors.cokelat,
                height: 1.4,
              ),
            ),
          ],
          if (log.photoUrl != null && log.photoUrl!.isNotEmpty) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                log.photoUrl!,
                width: double.infinity,
                height: 150,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 100,
                  alignment: Alignment.center,
                  color: PekaColors.abuFoto,
                  child: const Text(
                    'Foto tidak tersedia',
                    style: TextStyle(color: PekaColors.cokelatTeks),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
