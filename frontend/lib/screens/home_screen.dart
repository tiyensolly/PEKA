import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_theme.dart';
import '../models/daily_log_model.dart';
import '../services/api_service.dart';
import '../widgets/daily_log_card.dart';
import 'note_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  List<DailyLogModel> _logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadLogs();
  }

  Future<void> loadLogs() async {
    if (_logs.isEmpty) {
      setState(() => _isLoading = true);
    }
    try {
      final monthParam = DateFormat('yyyy-MM').format(_selectedMonth);
      final data = await ApiService.getLogs(month: monthParam);
      if (mounted) setState(() => _logs = data);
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

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
      );
      _logs = [];
    });
    loadLogs();
  }

  Future<void> _handleFavorite(DailyLogModel log) async {
    try {
      await ApiService.toggleFavorite(log.uuid);
      await loadLogs();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _handleEdit(DailyLogModel log) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => NoteFormScreen(existingLog: log)),
    );
    if (updated == true) loadLogs();
  }

  Future<void> _handleDelete(DailyLogModel log) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: PekaColors.krim,
        title: const Text('Hapus catatan?'),
        content: const Text('Catatan yang dihapus tidak dapat dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: PekaColors.bahaya),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ApiService.deleteLog(log.uuid);
      await loadLogs();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat('MMMM yyyy', 'id_ID').format(_selectedMonth);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _MonthArrow(
                  icon: Icons.chevron_left,
                  onTap: () => _changeMonth(-1),
                ),
                const SizedBox(width: 18),
                Text(
                  monthLabel,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: PekaColors.cokelat,
                  ),
                ),
                const SizedBox(width: 18),
                _MonthArrow(
                  icon: Icons.chevron_right,
                  onTap: () => _changeMonth(1),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: PekaColors.cokelat),
                  )
                : _logs.isEmpty
                ? RefreshIndicator(
                    onRefresh: loadLogs,
                    child: ListView(
                      children: const [
                        SizedBox(height: 120),
                        Center(
                          child: Text(
                            'Belum ada catatan di bulan ini.\nKetuk tombol + untuk mulai mencatat.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: PekaColors.cokelatTeks,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: loadLogs,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                      itemCount: _logs.length,
                      itemBuilder: (context, index) {
                        final log = _logs[index];
                        return DailyLogCard(
                          log: log,
                          onToggleFavorite: () => _handleFavorite(log),
                          onEdit: () => _handleEdit(log),
                          onDelete: () => _handleDelete(log),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _MonthArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MonthArrow({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 30,
        height: 30,
        decoration: const BoxDecoration(
          color: PekaColors.beige,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: PekaColors.cokelat),
      ),
    );
  }
}
