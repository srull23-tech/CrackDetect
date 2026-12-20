import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../model/hasil_deteksi.dart';
import '../../service/api_service.dart';
import '../../service/auth_service.dart';
import '../../service/riwayat_service.dart';
import '../../widget/foto_beton.dart';
import '../../widget/komponen.dart';
import '../../widget/tema.dart';
import 'kartu_hasil.dart';

class HasilScanPage extends StatefulWidget {
  final File foto;
  const HasilScanPage({super.key, required this.foto});

  @override
  State<HasilScanPage> createState() => _HasilScanPageState();
}

class _HasilScanPageState extends State<HasilScanPage> {
  final _nama = TextEditingController();
  final _catatan = TextEditingController();
  HasilDeteksi? _hasil;
  String? _pesanGagal;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    // initState berjalan sekali saat halaman dibuka. Ketika mengetik, foto tidak dikirim ulang.
    _deteksi();
  }

  @override
  void dispose() {
    _nama.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _deteksi() async {
    setState(() {
      _hasil = null;
      _pesanGagal = null;
    });
    try {
      final hasil = await ApiService.prediksiRetakan(widget.foto);
      if (mounted) setState(() => _hasil = hasil);
    } on TimeoutException {
      _gagal('Server terlalu lama merespons. Coba lagi.');
    } on FormatException {
      _gagal('Jawaban server tidak berisi hasil deteksi yang valid.');
    } on IOException {
      _gagal('Periksa foto, koneksi, dan alamat server deteksi.');
    } catch (e) {
      _gagal(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _gagal(String pesan) {
    if (mounted) setState(() => _pesanGagal = pesan);
  }

  Future<void> _simpan() async {
    final hasil = _hasil;
    if (hasil == null || _menyimpan) return;
    final nama = _nama.text.trim();
    final user = AuthService.instance.currentUser;
    if (nama.isEmpty) {
      tampilPesan(context, 'Nama pemeriksaan wajib diisi.');
      return;
    }
    if (user == null) {
      tampilPesan(context, 'Sesi berakhir. Silakan masuk kembali.');
      return;
    }
    setState(() => _menyimpan = true);
    try {
      await RiwayatService.simpanHasil(
        foto: widget.foto,
        hasil: hasil,
        userId: user.id,
        nama: nama,
        catatan: _catatan.text.trim(),
      );
      if (!mounted) return;
      tampilPesan(context, 'Pemeriksaan berhasil disimpan ke riwayat.');
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      tampilPesan(context, 'Gagal menyimpan pemeriksaan. Periksa penyimpanan perangkat.');
    }
  }

  Widget _statusDeteksi() {
    if (_pesanGagal != null) return PesanKosong(_pesanGagal!, ulang: _deteksi);
    if (_hasil != null) return KartuHasil(hasil: _hasil!);
    return const Panel(
      children: [
        Center(child: CircularProgressIndicator()),
        SizedBox(height: 12),
        Text('Menganalisis permukaan beton…', textAlign: TextAlign.center),
      ],
    );
  }

  // Jika onPressed bernilai null, Flutter menonaktifkan tombol.
  Widget _tombolSimpan() {
    return ElevatedButton.icon(
      onPressed: _hasil == null || _menyimpan ? null : _simpan,
      icon: const Icon(Icons.save_outlined),
      label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan ke Riwayat'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Deteksi')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            FotoBeton(widget.foto),
            const SizedBox(height: 20),
            _statusDeteksi(),
            const SizedBox(height: 24),
            const Text('Informasi Pemeriksaan', style: judul),
            const SizedBox(height: 14),
            TextField(
              controller: _nama,
              decoration: const InputDecoration(
                labelText: 'Nama Pemeriksaan',
                hintText: 'Contoh: Beton Gedung A',
                prefixIcon: Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _catatan,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.notes),
              ),
            ),
            const SizedBox(height: 20),
            _tombolSimpan(),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _menyimpan ? null : () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Kembali ke Pilih Gambar'),
            ),
          ],
        ),
      ),
    );
  }
}
