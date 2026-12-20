import 'package:flutter/material.dart';

import '../../model/comment_item.dart';
import '../../service/app_events.dart';
import '../../service/auth_service.dart';
import '../../service/komentar_service.dart';
import '../../widget/komponen.dart';
import '../../widget/tema.dart';
import 'komentar_form.dart';
import 'komentar_item.dart';

class TentangPage extends StatefulWidget {
  const TentangPage({super.key});

  @override
  State<TentangPage> createState() => _TentangPageState();
}

class _TentangPageState extends State<TentangPage> {
  List<CommentItem> _komentar = [];
  bool _memuat = true;
  bool _gagal = false;

  @override
  void initState() {
    super.initState();
    AppEvents.instance.profileRevision.addListener(_muat);
    _muat();
  }

  @override
  void dispose() {
    AppEvents.instance.profileRevision.removeListener(_muat);
    super.dispose();
  }

  Future<void> _muat() async {
    try {
      final data = await KomentarService.semua();
      if (!mounted) return;
      setState(() {
        _komentar = data;
        _memuat = false;
        _gagal = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _memuat = false;
        _gagal = true;
      });
    }
  }

  Future<void> _edit(CommentItem item) async {
    final berubah = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        child: SingleChildScrollView(
          child: KomentarForm(data: item, selesai: () => Navigator.pop(context, true)),
        ),
      ),
    );
    if (berubah == true && mounted) await _muat();
  }

  Future<void> _hapus(CommentItem item) async {
    final setuju = await konfirmasi(
      context,
      'Hapus Komentar?',
      'Komentar ini akan dihapus permanen.',
    );
    if (!setuju || !mounted) return;
    try {
      await KomentarService.hapus(item.id);
      if (!mounted) return;
      tampilPesan(context, 'Komentar berhasil dihapus.');
      await _muat();
    } catch (_) {
      if (mounted) tampilPesan(context, 'Gagal menghapus komentar.');
    }
  }

  Widget _informasi() {
    return const Panel(
      children: [
        Icon(Icons.document_scanner_outlined, color: biru, size: 52),
        Text('CrackDetect', style: judul, textAlign: TextAlign.center),
        Text('Concrete Crack Detection', textAlign: TextAlign.center, style: keterangan),
        SizedBox(height: 18),
        Text('Tentang CrackDetect', style: judul),
        Text(
          'Aplikasi ini membantu mengenali pola retakan pada foto permukaan beton melalui pengolahan citra dan klasifikasi.',
          style: keterangan,
        ),
        SizedBox(height: 16),
        Text('Teknologi', style: judul),
        Text(
          'Flutter dan Dart • Pengolahan citra digital • KNN dan SVM',
          style: keterangan,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: RefreshIndicator(
        onRefresh: _muat,
        child: ListView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _informasi(),
            const SizedBox(height: 16),
            KomentarForm(selesai: _muat),
            const SizedBox(height: 20),
            Text('Komentar Pengguna (${_komentar.length})', style: judul),
            if (_memuat)
              const Center(child: CircularProgressIndicator())
            else if (_gagal)
              PesanKosong('Komentar gagal dimuat.', ulang: _muat)
            else if (_komentar.isEmpty)
              const PesanKosong('Belum ada komentar.')
            else
              for (final item in _komentar)
                KomentarItem(
                  data: item,
                  bolehEdit: user != null && (user.isAdmin || item.userId == user.id),
                  onEdit: () => _edit(item),
                  onHapus: () => _hapus(item),
                ),
            const SizedBox(height: 24),
            const Text(
              'Versi 1.0.0 • Kelompok 5',
              textAlign: TextAlign.center,
              style: keterangan,
            ),
            const Text(
              'Pengolahan Citra dan Mobile Programming',
              textAlign: TextAlign.center,
              style: keterangan,
            ),
          ],
        ),
      ),
    );
  }
}
