import 'package:flutter/material.dart';

import '../../model/inspection.dart';
import '../../service/app_events.dart';
import '../../service/auth_service.dart';
import '../../service/riwayat_service.dart';
import '../../widget/komponen.dart';
import 'riwayat_form.dart';
import 'riwayat_item.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  List<Inspection> _data = [];
  String _kata = '';
  bool _memuat = true;
  bool _gagal = false;

  @override
  void initState() {
    super.initState();
    AppEvents.instance.historyRevision.addListener(_muat);
    _muat();
  }

  @override
  void dispose() {
    AppEvents.instance.historyRevision.removeListener(_muat);
    super.dispose();
  }

  Future<void> _muat() async {
    final user = AuthService.instance.currentUser;
    if (user == null) return;
    try {
      final data = await RiwayatService.milikUser(user.id);
      if (!mounted) return;
      setState(() {
        _data = data;
        _gagal = false;
        _memuat = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _gagal = true;
        _memuat = false;
      });
    }
  }

  Future<void> _ubah(Inspection data) async {
    final baru = await showDialog<Inspection>(
      context: context,
      builder: (_) => RiwayatForm(data: data),
    );
    if (baru == null || !mounted) return;
    try {
      await RiwayatService.ubah(baru);
      if (!mounted) return;
      tampilPesan(context, 'Pemeriksaan berhasil diperbarui.');
      await _muat();
    } catch (_) {
      if (mounted) tampilPesan(context, 'Gagal memperbarui pemeriksaan.');
    }
  }

  Future<void> _hapus(Inspection data) async {
    final setuju = await konfirmasi(
      context,
      'Hapus Pemeriksaan?',
      'Hapus "${data.name}" beserta foto yang disimpan?',
    );
    if (!setuju || !mounted) return;
    try {
      await RiwayatService.hapusDenganFoto(data);
      if (mounted) tampilPesan(context, 'Pemeriksaan berhasil dihapus.');
    } catch (_) {
      if (mounted) tampilPesan(context, 'Riwayat atau foto gagal dihapus.');
    }
  }

  Widget _daftar() {
    if (_memuat) return const Center(child: CircularProgressIndicator());
    if (_gagal) return PesanKosong('Gagal memuat riwayat.', ulang: _muat);
    if (_data.isEmpty) {
      return const PesanKosong('Belum ada riwayat. Simpan hasil dari menu deteksi.');
    }
    final hasil = <Inspection>[];
    for (final item in _data) {
      if (item.name.toLowerCase().contains(_kata) ||
          item.notes.toLowerCase().contains(_kata)) {
        hasil.add(item);
      }
    }
    if (hasil.isEmpty) return const PesanKosong('Pemeriksaan tidak ditemukan.');
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: hasil.length,
        itemBuilder: (context, index) {
          final item = hasil[index];
          return RiwayatItem(
            data: item,
            onEdit: () => _ubah(item),
            onHapus: () => _hapus(item),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Deteksi'),
        actions: [
          IconButton(
            onPressed: _muat,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: KolomPencarian(
              petunjuk: 'Cari nama atau catatan...',
              onChanged: (isi) => setState(() => _kata = isi.trim().toLowerCase()),
            ),
          ),
          Expanded(child: _daftar()),
        ],
      ),
    );
  }
}
