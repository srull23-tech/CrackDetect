import 'package:flutter/material.dart';

import '../../helpers/auth_validators.dart';
import '../../service/auth_service.dart';
import '../../widget/kolom_password.dart';
import '../../widget/komponen.dart';
import '../../widget/tema.dart';
import '../menu_utama.dart';
import 'daftar_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _akun = TextEditingController();
  final _password = TextEditingController();
  bool _proses = false;
  String? _error;

  @override
  void dispose() {
    _akun.dispose();
    _password.dispose();
    super.dispose();
  }

  void _isiDemo() {
    _akun.text = AuthService.defaultAdminUsername;
    _password.text = AuthService.defaultAdminPassword;
    setState(() => _error = null);
  }

  Future<void> _masuk() async {
    if (_proses || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _proses = true;
      _error = null;
    });
    try {
      await AuthService.instance.login(identifier: _akun.text, password: _password.text);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MenuUtama()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is AuthException ? e.message : 'Gagal masuk. Silakan coba lagi.';
        _proses = false;
      });
    }
  }

  Widget _formLogin() {
    return Form(
      key: _form,
      child: Panel(
        children: [
          const Text('Masuk ke Akun', style: judul),
          const SizedBox(height: 16),
          TextFormField(
            controller: _akun,
            validator: AuthValidators.identifier,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email atau Username',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          KolomPassword(
            controller: _password,
            label: 'Password',
            validator: (isi) => AuthValidators.password(isi, forLogin: true),
          ),
          if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: _proses ? null : _masuk,
            child: Text(_proses ? 'Memeriksa...' : 'Masuk'),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Belum punya akun?'),
              TextButton(
                onPressed: _proses
                    ? null
                    : () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const DaftarPage()),
                      ),
                child: const Text('Daftar'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const Icon(Icons.document_scanner_outlined, color: biru, size: 60),
                Text('CrackDetect', style: judul.copyWith(fontSize: 30)),
                const Text('CONCRETE CRACK DETECTION', style: keterangan),
                const SizedBox(height: 24),
                _formLogin(),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    title: const Text('Akun Admin (Demo)'),
                    subtitle: const Text('Username admin • Password admin123'),
                    trailing: TextButton(
                      onPressed: _proses ? null : _isiDemo,
                      child: const Text('Isi'),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('CrackDetect by Kelompok 5', style: keterangan),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
