import 'package:flutter/material.dart';

import '../../model/comment_item.dart';
import '../../service/auth_service.dart';
import '../../service/komentar_service.dart';
import '../../widget/komponen.dart';
import '../../widget/tema.dart';

class KomentarForm extends StatefulWidget {
  final CommentItem? data;
  final VoidCallback selesai;
  const KomentarForm({super.key, this.data, required this.selesai});

  @override
  State<KomentarForm> createState() => _KomentarFormState();
}

class _KomentarFormState extends State<KomentarForm> {
  final _pesan = TextEditingController();
  int _rating = 5;
  bool _proses = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _rating = widget.data?.rating ?? 5;
    _pesan.text = widget.data?.message ?? '';
  }

  @override
  void dispose() {
    _pesan.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final user = AuthService.instance.currentUser;
    final pesan = _pesan.text.trim();
    final lama = widget.data;
    if (user == null || _proses) return;
    if (pesan.isEmpty) {
      setState(() => _error = 'Komentar tidak boleh kosong.');
      return;
    }
    setState(() {
      _proses = true;
      _error = null;
    });
    try {
      if (lama == null) {
        await KomentarService.tambah(userId: user.id, rating: _rating, message: pesan);
      } else {
        await KomentarService.ubah(id: lama.id, rating: _rating, message: pesan);
      }
      if (!mounted) return;
      _pesan.clear();
      setState(() {
        _rating = 5;
        _proses = false;
      });
      FocusScope.of(context).unfocus();
      tampilPesan(
        context,
        lama == null ? 'Komentar berhasil dikirim.' : 'Komentar berhasil diperbarui.',
      );
      widget.selesai();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _proses = false;
        _error = 'Gagal menyimpan komentar.';
      });
    }
  }

  Widget _bintang() {
    return Wrap(
      children: [
        for (int i = 1; i <= 5; i++)
          IconButton(
            tooltip: '$i bintang',
            onPressed: _proses ? null : () => setState(() => _rating = i),
            icon: Icon(
              i <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
              color: Colors.amber.shade700,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.data != null;
    return Panel(
      children: [
        Text(edit ? 'Edit Komentar' : 'Komentar & Masukan', style: judul),
        if (!edit)
          Text(
            "Mengirim sebagai ${AuthService.instance.currentUser?.username ?? ''}",
            style: keterangan,
          ),
        const SizedBox(height: 12),
        const Text('Berikan penilaian'),
        _bintang(),
        TextField(
          controller: _pesan,
          enabled: !_proses,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Tulis komentar atau saran kamu...',
            errorText: _error,
          ),
        ),
        const SizedBox(height: 14),
        ElevatedButton(
          onPressed: _proses ? null : _simpan,
          child: Text(edit ? 'Simpan' : 'Kirim Komentar'),
        ),
        if (edit)
          TextButton(
            onPressed: _proses ? null : () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
      ],
    );
  }
}
