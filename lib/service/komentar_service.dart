import '../helpers/database_helper.dart';
import '../model/comment_item.dart';

class KomentarService {
  static Future<int> tambah({
    required int userId,
    required int rating,
    required String message,
  }) async {
    final db = await DatabaseHelper.instance.database;

    return db.insert('comments', {
      'userId': userId,
      'rating': rating,
      'message': message,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': null,
    });
  }

  static Future<List<CommentItem>> semua() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery('''
      SELECT
        c.id,
        c.userId,
        c.rating,
        c.message,
        c.createdAt,
        c.updatedAt,
        COALESCE(u.username, 'Pengguna') AS username
      FROM comments c
      LEFT JOIN users u ON u.id = c.userId
      ORDER BY c.id DESC
    ''');

    return result.map(CommentItem.fromMap).toList();
  }

  static Future<int> ubah({
    required int id,
    required int rating,
    required String message,
  }) async {
    final db = await DatabaseHelper.instance.database;

    return db.update(
      'comments',
      {'rating': rating, 'message': message, 'updatedAt': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> hapus(int id) async {
    final db = await DatabaseHelper.instance.database;

    return db.delete('comments', where: 'id = ?', whereArgs: [id]);
  }
}
