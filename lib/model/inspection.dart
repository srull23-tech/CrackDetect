class Inspection {
  final int? id;
  final String name;
  final String imagePath;
  final String date;
  final String notes;

  // Riwayat versi lama bisa belum memiliki label atau skor.
  final String? resultLabel;
  final double? confidence;

  // Pemilik riwayat (relasi ke tabel users).
  final int? userId;

  const Inspection({
    this.id,
    required this.name,
    required this.imagePath,
    required this.date,
    required this.notes,
    this.resultLabel,
    this.confidence,
    this.userId,
  });

  // Mengubah objek Inspection menjadi Map untuk SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imagePath': imagePath,
      'date': date,
      'notes': notes,
      'resultLabel': resultLabel,
      'confidence': confidence,
      'userId': userId,
    };
  }

  // Mengubah data dari SQLite menjadi objek Inspection.
  factory Inspection.fromMap(Map<String, dynamic> map) {
    return Inspection(
      id: map['id'] as int?,
      name: map['name'] as String,
      imagePath: map['imagePath'] as String,
      date: map['date'] as String,
      notes: map['notes'] as String,
      resultLabel: map['resultLabel'] as String?,
      confidence: (map['confidence'] as num?)?.toDouble(),
      userId: map['userId'] as int?,
    );
  }
}
