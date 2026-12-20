import 'package:flutter/material.dart';

import '../../helpers/auth_validators.dart';
import '../../service/auth_service.dart';
import '../../service/riwayat_service.dart';
import '../../widget/komponen.dart';
import '../../widget/tema.dart';
import 'hapus_akun.dart';
import 'login_page.dart';
import 'ubah_password.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final _auth = AuthService.instance;
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  int? _jumlah;
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    final user = _auth.currentUser;
    if (user == null) return;
    _nama.text = user.username;
    _email.text = user.email;
    _muatJumlah(user.id);
  }

  Future<void> _muatJumlah(int id) async {
    try {
      final jumlah = await RiwayatService.jumlah(id);
      if (mounted) setState(() => _jumlah = jumlah);
    } catch (_) {
      if (mounted) tampilPesan(context, 'Jumlah riwayat gagal dimuat.');
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_sibuk || !_form.currentState!.validate()) return;
    setState(() => _sibuk = true);
    try {
      final user = await _auth.updateProfile(username: _nama.text, email: _email.text);
      if (!mounted) return;
      _nama.text = user.username;
      _email.text = user.email;
      tampilPesan(context, 'Profil berhasil diperbarui.');
    } catch (e) {
      if (mounted) {
        tampilPesan(context, e is AuthException ? e.message : 'Profil gagal diperbarui.');
      }
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  void _kembaliLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> _keluar() async {
    final setuju = await konfirmasi(
      context,
      'Keluar dari Akun?',
      'Kamu perlu masuk lagi untuk membuka riwayat.',
      aksi: 'Keluar',
    );
    if (!setuju || !mounted) return;
    setState(() => _sibuk = true);
    try {
      await _auth.logout();
      if (mounted) _kembaliLogin();
    } catch (_) {
      if (!mounted) return;
      setState(() => _sibuk = false);
      tampilPesan(context, 'Gagal keluar. Coba lagi.');
    }
  }

  Future<void> _hapus() async {
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const HapusAkun(),
    );
    if (password == null || !mounted) return;
    setState(() => _sibuk = true);
    try {
      await _auth.deleteAccount(password: password);
      if (mounted) _kembaliLogin();
    } catch (e) {
      if (!mounted) return;
      setState(() => _sibuk = false);
      tampilPesan(context, e is AuthException ? e.message : 'Gagal menghapus akun.');
    }
  }

  Widget _formProfil() {
    return Form(
      key: _form,
      child: Panel(
        children: [
          const Text('Edit Profil', style: judul),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nama,
            validator: AuthValidators.username,
            decoration: const InputDecoration(
              labelText: 'Username',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _email,
            validator: AuthValidators.email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _sibuk ? null : _simpan,
            child: const Text('Simpan Perubahan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Sesi berakhir.')));
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Akun')),
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: _sibuk,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: CircleAvatar(radius: 36, child: Text(user.initial, style: judul)),
              ),
              const SizedBox(height: 12),
              Text(user.username, style: judul, textAlign: TextAlign.center),
              Text(user.email, style: keterangan, textAlign: TextAlign.center),
              Text(
                "${user.isAdmin ? 'Admin' : 'Pengguna'} • ${_jumlah ?? '—'} riwayat pemeriksaan",
                textAlign: TextAlign.center,
              ),
              if (user.isAdmin)
                const Text(
                  'Kamu dapat mengelola artikel melalui menu News.',
                  textAlign: TextAlign.center,
                  style: keterangan,
                ),
              const SizedBox(height: 20),
              _formProfil(),
              const SizedBox(height: 16),
              const UbahPassword(),
              const SizedBox(height: 16),
              if (!user.isAdmin)
                TextButton.icon(
                  onPressed: _hapus,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus Akun Saya'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red.shade800),
                ),
              OutlinedButton.icon(
                onPressed: _keluar,
                icon: const Icon(Icons.logout),
                label: const Text('Keluar dari Akun'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
