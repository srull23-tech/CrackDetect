import 'package:flutter/material.dart';

import '../../model/hasil_deteksi.dart';
import '../../widget/tema.dart';

class KartuHasil extends StatelessWidget {
  final HasilDeteksi hasil;
  const KartuHasil({super.key, required this.hasil});

  @override
  Widget build(BuildContext context) {
    Color warna = biru;
    IconData ikon = Icons.info_outline;
    String pesan = 'Periksa arti label ini pada server deteksi.';
    if (hasil.retak == true) {
      warna = Colors.red.shade700;
      ikon = Icons.warning_amber_rounded;
      pesan = 'Model mendeteksi pola retakan pada foto. Lakukan pemeriksaan lanjutan.';
    } else if (hasil.retak == false) {
      warna = Colors.green.shade800;
      ikon = Icons.check_circle_outline;
      pesan = 'Model tidak mendeteksi pola retakan pada area foto ini.';
    }
    return Card(
      color: warna.withValues(alpha: 0.07),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(ikon, color: warna, size: 46),
            const SizedBox(height: 8),
            Text(
              hasil.label,
              style: judul.copyWith(color: warna, fontSize: 20),
              textAlign: TextAlign.center,
            ),
            if (hasil.skor != null) Text('Skor model: ${formatSkor(hasil.skor!)}'),
            const SizedBox(height: 10),
            Text(pesan, textAlign: TextAlign.center, style: keterangan),
          ],
        ),
      ),
    );
  }
}
