String formatTanggal(String? nilai, {bool denganJam = false}) {
  if (nilai == null || nilai.isEmpty) return '-';
  final tanggal = DateTime.tryParse(nilai)?.toLocal();
  if (tanggal == null) return nilai;
  String duaDigit(int angka) => angka.toString().padLeft(2, '0');
  final hari = '${duaDigit(tanggal.day)}/${duaDigit(tanggal.month)}/${tanggal.year}';
  if (!denganJam) return hari;
  return '$hari ${duaDigit(tanggal.hour)}:${duaDigit(tanggal.minute)}';
}
