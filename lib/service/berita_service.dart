import '../helpers/database_helper.dart';
import '../model/news.dart';

class BeritaService {
  static Future<int> tambah(NewsArticle article) async {
    final db = await DatabaseHelper.instance.database;

    final map = article.toMap(includeId: false);
    map['createdAt'] ??= DateTime.now().toIso8601String();

    return db.insert('news', map);
  }

  static Future<List<NewsArticle>> semua() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery('''
      SELECT
        n.*,
        u.username AS authorName
      FROM news n
      LEFT JOIN users u ON u.id = n.authorId
      ORDER BY n.id DESC
    ''');

    return result.map(NewsArticle.fromMap).toList();
  }

  static Future<NewsArticle?> detail(int id) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery(
      '''
      SELECT
        n.*,
        u.username AS authorName
      FROM news n
      LEFT JOIN users u ON u.id = n.authorId
      WHERE n.id = ?
      LIMIT 1
    ''',
      [id],
    );

    if (result.isEmpty) return null;

    return NewsArticle.fromMap(result.first);
  }

  static Future<int> ubah(NewsArticle article) async {
    final db = await DatabaseHelper.instance.database;

    final map = article.toMap(includeId: false);
    if (map['createdAt'] == null) {
      map.remove('createdAt');
    }

    return db.update('news', map, where: 'id = ?', whereArgs: [article.id]);
  }

  static Future<int> hapus(int id) async {
    final db = await DatabaseHelper.instance.database;

    return db.delete('news', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> jumlah() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery('SELECT COUNT(*) AS total FROM news');

    return (result.first['total'] as int?) ?? 0;
  }
}
