import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../widget/foto_beton.dart';
import '../../widget/komponen.dart';
import '../../widget/tema.dart';
import 'hasil_scan_page.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final _picker = ImagePicker();
  File? _foto;
  bool _memilih = false;

  Future<void> _pilihFoto(ImageSource sumber) async {
    if (_memilih) return;
    setState(() => _memilih = true);
    try {
      final gambar = await _picker.pickImage(source: sumber, imageQuality: 90);
      if (gambar != null && mounted) {
        setState(() => _foto = File(gambar.path));
      }
    } catch (_) {
      if (mounted) tampilPesan(context, 'Gagal mengambil foto. Periksa izin aplikasi.');
    } finally {
      if (mounted) setState(() => _memilih = false);
    }
  }

  // Bawa foto ke halaman hasil. Permintaan API dimulai di sana.
  void _bukaHasil() {
    final foto = _foto;
    if (foto == null) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => HasilScanPage(foto: foto)));
  }

  Widget _pratinjau() {
    if (_foto != null) return FotoBeton(_foto!, tinggi: 320);
    return const SizedBox(
      height: 320,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate_outlined, color: biru, size: 80),
          SizedBox(height: 16),
          Text('Belum ada gambar', style: judul),
          Text('Pilih foto beton untuk memulai.', style: keterangan),
        ],
      ),
    );
  }

  Widget _tombolFoto(String teks, IconData ikon, ImageSource sumber) {
    return OutlinedButton.icon(
      onPressed: _memilih ? null : () => _pilihFoto(sumber),
      icon: Icon(ikon),
      label: Text(teks),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Gambar')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Text(
              'Periksa Permukaan Beton',
              textAlign: TextAlign.center,
              style: judul.copyWith(fontSize: 23),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ambil foto atau pilih gambar beton dari galeri.',
              textAlign: TextAlign.center,
              style: keterangan,
            ),
            const SizedBox(height: 24),
            Card(child: _pratinjau()),
            const SizedBox(height: 18),
            _tombolFoto('Ambil dari Kamera', Icons.camera_alt_outlined, ImageSource.camera),
            const SizedBox(height: 12),
            _tombolFoto(
              'Pilih dari Galeri',
              Icons.photo_library_outlined,
              ImageSource.gallery,
            ),
            if (_foto != null)
              TextButton.icon(
                onPressed: _memilih ? null : () => setState(() => _foto = null),
                icon: const Icon(Icons.refresh),
                label: const Text('Ganti Gambar'),
              ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _foto == null || _memilih ? null : _bukaHasil,
              icon: const Icon(Icons.search),
              label: const Text('Proses Deteksi'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pastikan server deteksi aktif sebelum memproses gambar.',
              textAlign: TextAlign.center,
              style: keterangan,
            ),
          ],
        ),
      ),
    );
  }
}
