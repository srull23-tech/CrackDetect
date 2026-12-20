import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../helpers/database_helper.dart';
import '../model/hasil_deteksi.dart';
import '../model/inspection.dart';
import 'app_events.dart';

class RiwayatService {
  // Foto dari kamera bisa bersifat sementara. Salin sebelum menyimpan alamatnya.
  static Future<void> simpanHasil({
    required File foto,
    required HasilDeteksi hasil,
    required int userId,
    required String nama,
    required String catatan,
  }) async {
    final folder = await getApplicationDocumentsDirectory();
    final waktu = DateTime.now();
    var ekstensi = p.extension(foto.path);
    if (ekstensi.isEmpty) ekstensi = '.jpg';
    final namaFile = 'inspection_${waktu.microsecondsSinceEpoch}$ekstensi';
    final salinan = await foto.copy(p.join(folder.path, namaFile));
    try {
      await tambah(
        Inspection(
          name: nama,
          notes: catatan,
          userId: userId,
          imagePath: salinan.path,
          date: waktu.toIso8601String(),
          resultLabel: hasil.label,
          confidence: hasil.skor,
        ),
      );
    } catch (_) {
      // Jangan tinggalkan salinan foto jika SQLite gagal menyimpan data.
      if (await salinan.exists()) await salinan.delete();
      rethrow;
    }
    AppEvents.instance.notifyHistoryChanged();
  }

  static Future<void> hapusDenganFoto(Inspection data) async {
    await hapus(data.id!);
    AppEvents.instance.notifyHistoryChanged();
    final foto = File(data.imagePath);
    if (data.imagePath.isNotEmpty && await foto.exists()) await foto.delete();
  }

  static Future<int> tambah(Inspection inspection) async {
    final db = await DatabaseHelper.instance.database;

    return db.insert(
      'inspections',
      inspection.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Inspection>> semua() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query('inspections', orderBy: 'id DESC');

    return result.map(Inspection.fromMap).toList();
  }

  static Future<List<Inspection>> milikUser(int userId) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'inspections',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );

    return result.map(Inspection.fromMap).toList();
  }

  static Future<int> jumlah(int userId) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM inspections WHERE userId = ?',
      [userId],
    );

    return (result.first['total'] as int?) ?? 0;
  }

  static Future<Inspection?> detail(int id) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'inspections',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Inspection.fromMap(result.first);
  }

  static Future<int> ubah(Inspection inspection) async {
    final db = await DatabaseHelper.instance.database;

    return db.update(
      'inspections',
      inspection.toMap(),
      where: 'id = ?',
      whereArgs: [inspection.id],
    );
  }

  static Future<int> hapus(int id) async {
    final db = await DatabaseHelper.instance.database;

    return db.delete('inspections', where: 'id = ?', whereArgs: [id]);
  }
}
