import 'package:flutter/material.dart';

import '../service/auth_service.dart';
import '../widget/tema.dart';
import 'akun/login_page.dart';
import 'menu_utama.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _gagal = false;

  @override
  void initState() {
    super.initState();
    _mulai();
  }

  Future<void> _mulai() async {
    setState(() => _gagal = false);
    try {
      await AuthService.instance.bootstrap();
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      if (!mounted) return;
      final sudahMasuk = AuthService.instance.isLoggedIn;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => sudahMasuk ? const MenuUtama() : const LoginPage(),
        ),
      );
    } catch (_) {
      if (mounted) setState(() => _gagal = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: biru,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 850),
            builder: (context, nilai, child) => Opacity(
              opacity: nilai,
              child: Transform.scale(scale: 0.8 + 0.2 * nilai, child: child),
            ),
            child: Column(
              children: [
                const Icon(Icons.document_scanner_outlined, size: 82, color: Colors.white),
                const Text(
                  'CrackDetect',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'CONCRETE CRACK DETECTION',
                  style: TextStyle(color: Colors.white70, letterSpacing: 2),
                ),
                const SizedBox(height: 32),
                if (_gagal) ...[
                  const Text(
                    'Data aplikasi gagal dimuat.',
                    style: TextStyle(color: Colors.white),
                  ),
                  FilledButton.tonal(onPressed: _mulai, child: const Text('Coba Lagi')),
                ] else
                  const CircularProgressIndicator(color: Colors.white),
                const SizedBox(height: 32),
                const Text('Kelompok 5', style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
