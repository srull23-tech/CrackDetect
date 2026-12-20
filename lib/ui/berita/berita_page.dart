import 'package:flutter/material.dart';

import '../../model/news.dart';
import '../../service/app_events.dart';
import '../../service/auth_service.dart';
import '../../service/berita_service.dart';
import '../../widget/komponen.dart';
import '../../widget/tema.dart';
import 'berita_detail.dart';
import 'berita_form.dart';
import 'berita_item.dart';

class BeritaPage extends StatefulWidget {
  const BeritaPage({super.key});

  @override
  State<BeritaPage> createState() => _BeritaPageState();
}

class _BeritaPageState extends State<BeritaPage> {
  List<NewsArticle> _artikel = [];
  String _kategori = 'Semua';
  String _kata = '';
  bool _memuat = true;
  bool _gagal = false;

  @override
  void initState() {
    super.initState();
    AppEvents.instance.profileRevision.addListener(_muat);
    AppEvents.instance.newsRevision.addListener(_muat);
    _muat();
  }

  @override
  void dispose() {
    AppEvents.instance.profileRevision.removeListener(_muat);
    AppEvents.instance.newsRevision.removeListener(_muat);
    super.dispose();
  }

  Future<void> _muat() async {
    try {
      final data = await BeritaService.semua();
      if (!mounted) return;
      setState(() {
        _artikel = data;
        if (!_daftarKategori().contains(_kategori)) _kategori = 'Semua';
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

  List<String> _daftarKategori() {
    final daftar = ['Semua'];
    for (final berita in _artikel) {
      if (!daftar.contains(berita.category)) daftar.add(berita.category);
    }
    return daftar;
  }

  List<NewsArticle> _cariBerita() {
    final hasil = <NewsArticle>[];
    for (final berita in _artikel) {
      final sesuai = _kategori == 'Semua' || berita.category == _kategori;
      final teks = '${berita.title} ${berita.description} ${berita.category}';
      if (sesuai && teks.toLowerCase().contains(_kata)) hasil.add(berita);
    }
    return hasil;
  }

  Widget _filter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final nama in _daftarKategori())
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(nama),
                selected: _kategori == nama,
                onSelected: (_) => setState(() => _kategori = nama),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasil = _cariBerita();
    final admin = AuthService.instance.isAdmin;
    return Scaffold(
      appBar: AppBar(
        title: const Text('News & Edukasi'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _muat,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: admin
          ? FloatingActionButton.extended(
              onPressed: () => bukaFormBerita(context),
              backgroundColor: biru,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Berita'),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _muat,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 94),
          children: [
            const Text('Informasi untuk Bangunan Lebih Baik', style: judul),
            const Text(
              'Temukan tips dan pengetahuan seputar retakan serta kondisi beton.',
              style: keterangan,
            ),
            const SizedBox(height: 14),
            KolomPencarian(
              petunjuk: 'Cari informasi...',
              onChanged: (isi) => setState(() => _kata = isi.trim().toLowerCase()),
            ),
            const SizedBox(height: 10),
            _filter(),
            const SizedBox(height: 16),
            const Text('Artikel Terbaru', style: judul),
            if (_memuat)
              const Center(child: CircularProgressIndicator())
            else if (_gagal)
              PesanKosong('Gagal memuat berita.', ulang: _muat)
            else if (hasil.isEmpty)
              PesanKosong(
                _artikel.isEmpty ? 'Belum ada berita.' : 'Artikel tidak ditemukan.',
              )
            else
              for (final artikel in hasil)
                BeritaItem(
                  data: artikel,
                  admin: admin,
                  onBuka: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => BeritaDetail(data: artikel)),
                  ),
                  onEdit: () => bukaFormBerita(context, artikel),
                  onHapus: () => hapusBerita(context, artikel),
                ),
          ],
        ),
      ),
    );
  }
}
