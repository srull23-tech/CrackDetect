import 'package:flutter/material.dart';

import '../../helpers/auth_validators.dart';
import '../../service/auth_service.dart';
import '../../widget/kolom_password.dart';
import '../../widget/komponen.dart';
import '../../widget/tema.dart';
import '../menu_utama.dart';

class DaftarPage extends StatefulWidget {
  const DaftarPage({super.key});

  @override
  State<DaftarPage> createState() => _DaftarPageState();
}

class _DaftarPageState extends State<DaftarPage> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _proses = false;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    if (_proses || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _proses = true);
    try {
      await AuthService.instance.register(
        username: _nama.text,
        email: _email.text,
        password: _password.text,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MenuUtama()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _proses = false);
      tampilPesan(
        context,
        e is AuthException ? e.message : 'Gagal mendaftar. Silakan coba lagi.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Panel(
              children: [
                const Text('Buat Akun Baru', style: judul),
                const Text('Setelah mendaftar, kamu otomatis masuk.', style: keterangan),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nama,
                  validator: AuthValidators.username,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    hintText: '3–20 huruf, angka, atau _',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _email,
                  validator: AuthValidators.email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 14),
                KolomPassword(
                  controller: _password,
                  label: 'Password',
                  validator: AuthValidators.password,
                ),
                const SizedBox(height: 14),
                KolomPassword(
                  controller: _konfirmasi,
                  label: 'Konfirmasi Password',
                  validator: (isi) => AuthValidators.confirmPassword(isi, _password.text),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _proses ? null : _daftar,
                  child: Text(_proses ? 'Mendaftar...' : 'Daftar & Masuk'),
                ),
                TextButton(
                  onPressed: _proses ? null : () => Navigator.pop(context),
                  child: const Text('Sudah punya akun? Masuk'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
