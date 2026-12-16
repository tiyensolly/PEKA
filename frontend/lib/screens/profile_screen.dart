import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/daily_log_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../widgets/daily_log_card.dart';
import 'note_form_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  UserModel? _user;
  List<DailyLogModel> _favorites = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        ApiService.getProfile(),
        ApiService.getFavoriteLogs(),
      ]);
      if (mounted) {
        setState(() {
          _user = results[0] as UserModel;
          _favorites = results[1] as List<DailyLogModel>;
        });
      }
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

  Future<void> _showEditNameDialog() async {
    if (_user == null) return;
    final ctrl = TextEditingController(text: _user!.name);
    final saved = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: PekaColors.krim,
        title: const Text('Ubah nama'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'Masukkan nama baru'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: PekaColors.cokelat,
              foregroundColor: PekaColors.krim,
            ),
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved == null || saved.length < 2) return;
    try {
      final updatedUser = await ApiService.updateName(saved);
      if (mounted) setState(() => _user = updatedUser);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/auth', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: PekaColors.cokelat),
      );
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: loadProfile,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: _logout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: PekaColors.bahaya,
                  side: const BorderSide(color: PekaColors.bahaya),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 6,
                  ),
                ),
                child: const Text(
                  'Keluar',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: PekaColors.beige,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: PekaColors.cokelat,
                    child: Text(
                      _user?.initial ?? 'P',
                      style: const TextStyle(
                        color: PekaColors.krim,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _user?.name ?? '-',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: PekaColors.cokelat,
                          ),
                        ),
                        Text(
                          _user?.email ?? '-',
                          style: const TextStyle(
                            fontSize: 12,
                            color: PekaColors.cokelatTeks,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _showEditNameDialog,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: PekaColors.cokelat,
                      side: const BorderSide(color: PekaColors.cokelat),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                    icon: const Text(
                      'Ubah nama',
                      style: TextStyle(fontSize: 12),
                    ),
                    label: const Icon(Icons.edit_outlined, size: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Catatan favorit',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: PekaColors.cokelat,
              ),
            ),
            const SizedBox(height: 12),
            if (_favorites.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 32),
                child: Center(
                  child: Text(
                    'Belum ada catatan favorit.\nKetuk titik tiga di Beranda untuk menandai favorit.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: PekaColors.cokelatTeks,
                      height: 1.5,
                    ),
                  ),
                ),
              )
            else
              ..._favorites.map(
                (log) => DailyLogCard(
                  log: log,
                  onToggleFavorite: () async {
                    await ApiService.toggleFavorite(log.uuid);
                    loadProfile();
                  },
                  onEdit: () async {
                    final updated = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NoteFormScreen(existingLog: log),
                      ),
                    );
                    if (updated == true) loadProfile();
                  },
                  onDelete: () async {
                    await ApiService.deleteLog(log.uuid);
                    loadProfile();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
