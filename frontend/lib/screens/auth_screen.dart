import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/peka_mascot.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _isLoading = false;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (!_isLogin && name.length < 2) {
      _showMsg('Nama minimal 2 karakter.');
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      _showMsg('Masukkan alamat email yang valid.');
      return;
    }
    if (password.length < 8) {
      _showMsg('Kata sandi minimal 8 karakter.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (_isLogin) {
        await ApiService.login(email: email, password: password);
      } else {
        await ApiService.register(name: name, email: email, password: password);
      }
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/stress-picker');
    } catch (e) {
      if (!mounted) return;
      _showMsg(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMsg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PekaColors.krim,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PekaLogoText(fontSize: 32),
              const SizedBox(height: 6),
              const Text(
                'Pantau emosi dan keluhan pencernaan',
                style: TextStyle(color: PekaColors.cokelat, fontSize: 13),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _TabPill(
                      label: 'Masuk',
                      active: _isLogin,
                      onTap: () => setState(() => _isLogin = true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TabPill(
                      label: 'Daftar',
                      active: !_isLogin,
                      onTap: () => setState(() => _isLogin = false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (!_isLogin) ...[
                const Text(
                  'Nama',
                  style: TextStyle(fontSize: 12, color: PekaColors.cokelatTeks),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Masukkan nama kamu',
                  ),
                ),
                const SizedBox(height: 16),
              ],
              const Text(
                'Email',
                style: TextStyle(fontSize: 12, color: PekaColors.cokelatTeks),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'nama@email.com'),
              ),
              const SizedBox(height: 16),
              const Text(
                'Kata sandi',
                style: TextStyle(fontSize: 12, color: PekaColors.cokelatTeks),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _passwordCtrl,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  hintText: 'Minimal 8 karakter',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: PekaColors.cokelat,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),
              if (_isLogin)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          backgroundColor: PekaColors.krim,
                          title: const Text('Lupa kata sandi?'),
                          content: const Text(
                            'Silakan daftar akun baru atau hubungi admin lokal untuk reset kata sandi.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Tutup'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text(
                      'Lupa kata sandi?',
                      style: TextStyle(
                        color: PekaColors.merahMudaTeks,
                        fontSize: 12,
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: PekaColors.kuning,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: PekaColors.garis),
                ),
                child: Text(
                  _isLogin
                      ? 'Catatanmu bersifat pribadi. PEKA bukan alat diagnosis'
                      : 'Dengan mendaftar, kamu memahami PEKA bukan alat diagnosis dan catatanmu bersifat pribadi.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: PekaColors.cokelat,
                    height: 1.4,
                  ),
                ),
              ),
              SizedBox(height: _isLogin ? 90 : 48),
              FilledButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(_isLogin ? 'Masuk' : 'Daftar'),
              ),
              if (!_isLogin) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Sudah punya akun? ',
                      style: TextStyle(
                        fontSize: 12,
                        color: PekaColors.merahMudaTeks,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _isLogin = true),
                      child: const Text(
                        'Masuk',
                        style: TextStyle(
                          fontSize: 12,
                          color: PekaColors.merahMudaTeks,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _TabPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? PekaColors.cokelat : PekaColors.beige,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? PekaColors.krim : PekaColors.cokelat,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
