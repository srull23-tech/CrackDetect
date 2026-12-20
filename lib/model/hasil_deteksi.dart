// Label selalu berasal dari API. Aplikasi hanya mengubah satuan skor.
class HasilDeteksi {
  final String label;
  final double? skor;

  const HasilDeteksi({required this.label, this.skor});

  factory HasilDeteksi.fromJson(Map<String, dynamic> data) {
    if (data.containsKey('error')) {
      throw Exception(data['error'] ?? 'Server gagal menganalisis gambar.');
    }

    final label = data['label'];
    if (label is! String || label.trim().isEmpty) {
      throw const FormatException('Label prediksi tidak tersedia.');
    }

    // API baru memakai 0–1. Versi lama sudah mengirim 0–100.
    final peluang = data['raw_probability'];
    final persen = data['confidence'];
    double? skor;
    if (peluang is num && peluang >= 0 && peluang <= 1) {
      skor = peluang * 100.0;
    } else if (persen is num && persen >= 0 && persen <= 100) {
      skor = persen.toDouble();
    }
    return HasilDeteksi(label: label.trim(), skor: skor);
  }

  // Jika server memakai label lain, tampilkan teks asli tanpa menebak kelasnya.
  bool? get retak {
    final kelas = label.toLowerCase();
    if (kelas.contains('positive')) return true;
    if (kelas.contains('negative')) return false;
    return null;
  }
}

String formatSkor(double nilai) {
  if (!nilai.isFinite || nilai < 0 || nilai > 100) return 'Tidak tersedia';
  final angka = nilai.toStringAsFixed(2);
  if (angka == '100.00') return '>99,99%';
  if (angka == '0.00' && nilai > 0) return '<0,01%';
  return "${angka.replaceAll('.', ',')}%";
}
