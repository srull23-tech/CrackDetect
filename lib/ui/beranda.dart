import 'package:flutter/material.dart';

import '../service/app_events.dart';
import '../service/auth_service.dart';
import '../service/berita_service.dart';
import '../service/riwayat_service.dart';
import '../widget/tema.dart';
import 'akun/profil_page.dart';
import 'scan/scan_page.dart';

class Beranda extends StatefulWidget {
  final VoidCallback bukaBerita;
  const Beranda({super.key, required this.bukaBerita});

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  final _perubahan = AppEvents.instance;
  int? _riwayat;
  int? _berita;

  @override
  void initState() {
    super.initState();
    _perubahan.historyRevision.addListener(_muatJumlah);
    _perubahan.newsRevision.addListener(_muatJumlah);
    _perubahan.profileRevision.addListener(_muatJumlah);
    _muatJumlah();
  }

  @override
  void dispose() {
    _perubahan.historyRevision.removeListener(_muatJumlah);
    _perubahan.newsRevision.removeListener(_muatJumlah);
    _perubahan.profileRevision.removeListener(_muatJumlah);
    super.dispose();
  }

  Future<void> _muatJumlah() async {
    final user = AuthService.instance.currentUser;
    if (user == null) return;
    try {
      final riwayat = await RiwayatService.jumlah(user.id);
      final berita = await BeritaService.jumlah();
      if (!mounted) return;
      setState(() {
        _riwayat = riwayat;
        _berita = berita;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _riwayat = null;
        _berita = null;
      });
    }
  }

  Widget _statistik(String label, int? jumlah, IconData ikon, Color warna) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(ikon, color: warna),
              Text(jumlah?.toString() ?? '—', style: judul.copyWith(fontSize: 24)),
              Text(label, style: keterangan),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kartuDeteksi() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3478DF), Color(0xFF17499D)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Icon(Icons.document_scanner_outlined, color: Colors.white, size: 38),
          ),
          const SizedBox(height: 16),
          Text(
            'Deteksi Retakan Beton',
            style: judul.copyWith(color: Colors.white, fontSize: 22),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pilih foto permukaan beton untuk memulai pemeriksaan.',
            style: TextStyle(color: Colors.white, height: 1.5),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: biru,
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ScanPage()),
            ),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Mulai Deteksi'),
          ),
        ],
      ),
    );
  }

  Widget _langkah(String nomor, String nama, String isi) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
      leading: CircleAvatar(child: Text(nomor)),
      title: Text(nama),
      subtitle: Text(isi),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text('CrackDetect'),
        leading: const Icon(Icons.home_work_outlined, color: biru),
        actions: [
          IconButton(
            tooltip: 'Lihat berita',
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: widget.bukaBerita,
          ),
          IconButton(
            tooltip: 'Profil & Akun',
            icon: CircleAvatar(child: Text(user?.initial ?? '?')),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilPage()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _muatJumlah,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              "Halo, ${user?.username ?? 'Pengguna'}!",
              style: judul.copyWith(fontSize: 26),
            ),
            Text(user?.email ?? '', style: keterangan),
            if (user?.isAdmin == true) const Text('Admin', style: TextStyle(color: biru)),
            const SizedBox(height: 20),
            Row(
              children: [
                _statistik('Riwayat Saya', _riwayat, Icons.history, biru),
                const SizedBox(width: 12),
                _statistik('Artikel Edukasi', _berita, Icons.newspaper, Colors.teal),
              ],
            ),
            const SizedBox(height: 20),
            _kartuDeteksi(),
            const SizedBox(height: 24),
            const Text('Cara Menggunakan', style: judul),
            _langkah('1', 'Pilih Foto Beton', 'Ambil foto baru atau pilih dari galeri.'),
            _langkah('2', 'Proses Gambar', 'Server menganalisis foto yang kamu kirim.'),
            _langkah('3', 'Lihat Hasil', 'Baca label dan simpan pemeriksaan ke riwayat.'),
            const Center(child: Text('CrackDetect by Kelompok 5', style: keterangan)),
          ],
        ),
      ),
    );
  }
}
