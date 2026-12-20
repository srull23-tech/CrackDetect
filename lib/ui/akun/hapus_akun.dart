import 'package:flutter/material.dart';

class HapusAkun extends StatefulWidget {
  const HapusAkun({super.key});

  @override
  State<HapusAkun> createState() => _HapusAkunState();
}

class _HapusAkunState extends State<HapusAkun> {
  String _password = '';
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Hapus Akun?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Semua riwayat, foto pemeriksaan, dan komentar milikmu akan dihapus permanen.',
          ),
          const SizedBox(height: 16),
          TextField(
            obscureText: true,
            onChanged: (isi) => setState(() => _password = isi),
            decoration: const InputDecoration(labelText: 'Masukkan password'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        TextButton(
          onPressed: _password.isEmpty ? null : () => Navigator.pop(context, _password),
          child: const Text('Hapus Akun', style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}
