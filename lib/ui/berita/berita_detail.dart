import 'package:flutter/material.dart';

import '../../helpers/format_tanggal.dart';
import '../../model/news.dart';
import '../../service/app_events.dart';
import '../../service/auth_service.dart';
import '../../service/berita_service.dart';
import '../../widget/komponen.dart';
import '../../widget/tema.dart';
import 'berita_form.dart';
import 'berita_item.dart';

// Tombol hapus tersedia di daftar dan di halaman detail.
Future<bool> hapusBerita(BuildContext context, NewsArticle berita) async {
  if (!AuthService.instance.isAdmin) return false;
  final setuju = await konfirmasi(
    context,
    'Hapus Berita?',
    'Hapus artikel "${berita.title}"?',
  );
  if (!setuju || !context.mounted) return false;
  try {
    await BeritaService.hapus(berita.id!);
    AppEvents.instance.notifyNewsChanged();
    if (context.mounted) tampilPesan(context, 'Berita berhasil dihapus.');
    return true;
  } catch (_) {
    if (context.mounted) tampilPesan(context, 'Gagal menghapus berita.');
    return false;
  }
}

class BeritaDetail extends StatefulWidget {
  final NewsArticle data;
  const BeritaDetail({super.key, required this.data});

  @override
  State<BeritaDetail> createState() => _BeritaDetailState();
}

class _BeritaDetailState extends State<BeritaDetail> {
  late NewsArticle _berita;

  @override
  void initState() {
    super.initState();
    _berita = widget.data;
  }

  Future<void> _edit() async {
    final baru = await bukaFormBerita(context, _berita);
    if (baru != null && mounted) setState(() => _berita = baru);
  }

  Future<void> _hapus() async {
    final selesai = await hapusBerita(context, _berita);
    if (mounted && selesai) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Artikel'),
        actions: [
          if (AuthService.instance.isAdmin) ...[
            IconButton(
              onPressed: _edit,
              tooltip: 'Edit berita',
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              onPressed: _hapus,
              tooltip: 'Hapus berita',
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: GambarBerita(data: _berita, tinggi: 220),
            ),
            const SizedBox(height: 18),
            Text(
              _berita.category,
              style: const TextStyle(color: biru, fontWeight: FontWeight.bold),
            ),
            Text(_berita.title, style: judul.copyWith(fontSize: 25)),
            const SizedBox(height: 12),
            Text("Penulis: ${_berita.authorName ?? 'Admin'}", style: keterangan),
            Text(
              '${formatTanggal(_berita.createdAt)} • ${_berita.readTime} baca',
              style: keterangan,
            ),
            if (_berita.updatedAt != null)
              Text('Diperbarui ${formatTanggal(_berita.updatedAt)}', style: keterangan),
            const SizedBox(height: 18),
            Text(_berita.description, style: const TextStyle(fontSize: 16, height: 1.6)),
            for (final bagian in _berita.sections) ...[
              const SizedBox(height: 20),
              Text(bagian.title, style: judul),
              const SizedBox(height: 8),
              Text(bagian.body, style: const TextStyle(height: 1.6, fontSize: 15)),
            ],
            const SizedBox(height: 24),
            const Panel(
              children: [
                Text(
                  'Artikel ini bersifat edukatif. Pemeriksaan teknis bangunan perlu dilakukan oleh tenaga ahli.',
                  style: keterangan,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
