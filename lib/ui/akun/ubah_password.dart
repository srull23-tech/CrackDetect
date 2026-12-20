import 'package:flutter/material.dart';

import '../../helpers/auth_validators.dart';
import '../../service/auth_service.dart';
import '../../widget/kolom_password.dart';
import '../../widget/komponen.dart';
import '../../widget/tema.dart';

class UbahPassword extends StatefulWidget {
  const UbahPassword({super.key});

  @override
  State<UbahPassword> createState() => _UbahPasswordState();
}

class _UbahPasswordState extends State<UbahPassword> {
  final _form = GlobalKey<FormState>();
  final _lama = TextEditingController();
  final _baru = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _proses = false;

  @override
  void dispose() {
    _lama.dispose();
    _baru.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Future<void> _ubah() async {
    if (_proses || !_form.currentState!.validate()) return;
    setState(() => _proses = true);
    try {
      await AuthService.instance.changePassword(
        currentPassword: _lama.text,
        newPassword: _baru.text,
      );
      if (!mounted) return;
      _lama.clear();
      _baru.clear();
      _konfirmasi.clear();
      tampilPesan(context, 'Password berhasil diubah.');
    } catch (e) {
      if (mounted) {
        tampilPesan(context, e is AuthException ? e.message : 'Gagal mengubah password.');
      }
    } finally {
      if (mounted) setState(() => _proses = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: Panel(
        children: [
          const Text('Ubah Password', style: judul),
          const SizedBox(height: 16),
          KolomPassword(
            controller: _lama,
            label: 'Password Saat Ini',
            validator: (isi) => AuthValidators.password(isi, forLogin: true),
          ),
          const SizedBox(height: 14),
          KolomPassword(
            controller: _baru,
            label: 'Password Baru',
            validator: AuthValidators.password,
          ),
          const SizedBox(height: 14),
          KolomPassword(
            controller: _konfirmasi,
            label: 'Konfirmasi Password Baru',
            validator: (isi) => AuthValidators.confirmPassword(isi, _baru.text),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: _proses ? null : _ubah,
            child: Text(_proses ? 'Memproses...' : 'Ubah Password'),
          ),
        ],
      ),
    );
  }
}
