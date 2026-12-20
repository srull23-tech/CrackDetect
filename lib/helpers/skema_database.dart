import 'package:sqflite/sqflite.dart';

import '../data/berita_awal.dart';

class SkemaDatabase {
  static Future<void> buat(Database db, int version) async {
    await db.execute('''
      CREATE TABLE inspections (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        imagePath TEXT NOT NULL,
        date TEXT NOT NULL,
        notes TEXT NOT NULL,
        resultLabel TEXT,
        confidence REAL,
        userId INTEGER
      )
    ''');

    await _createCommentsTable(db);
    await _createUsersTable(db);
    await _createNewsTable(db);
    await _createSessionTable(db);
    await _createIndexes(db);

    // Berita edukasi awal; authorId diisi saat bootstrap (klaim data yatim).
    await _seedInitialNews(db);
  }

  static Future<void> _seedInitialNews(DatabaseExecutor db) async {
    final seeds = buildSeedNewsArticles();

    // Insert terbalik agar artikel pertama mendapat id terbesar
    // sehingga tampil paling atas saat diurutkan berdasarkan id DESC.
    for (final article in seeds.reversed) {
      await db.insert('news', article.toMap(includeId: false));
    }
  }

  static Future<void> _createCommentsTable(Database db) async {
    await db.execute('''
      CREATE TABLE comments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        rating INTEGER NOT NULL,
        message TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        userId INTEGER
      )
    ''');
  }

  static Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL COLLATE NOCASE UNIQUE,
        email TEXT NOT NULL COLLATE NOCASE UNIQUE,
        passwordHash TEXT NOT NULL,
        passwordSalt TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user',
        createdAt TEXT NOT NULL,
        updatedAt TEXT
      )
    ''');
  }

  static Future<void> _createNewsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS news (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        imageUrl TEXT NOT NULL,
        iconKey TEXT NOT NULL DEFAULT 'article',
        readTime TEXT NOT NULL DEFAULT '5 menit',
        sections TEXT NOT NULL,
        authorId INTEGER,
        createdAt TEXT NOT NULL,
        updatedAt TEXT
      )
    ''');
  }

  static Future<void> _createSessionTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS session (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        userId INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _createIndexes(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_inspections_userId '
      'ON inspections(userId)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_comments_userId '
      'ON comments(userId)',
    );
    await db.execute('CREATE INDEX IF NOT EXISTS idx_news_authorId ON news(authorId)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_news_category ON news(category)');
  }

  static Future<void> perbarui(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE inspections ADD COLUMN resultLabel TEXT');
      await db.execute('ALTER TABLE inspections ADD COLUMN confidence REAL');
    }

    if (oldVersion < 3) {
      // Tabel komentar versi terbaru sudah menyertakan kolom userId.
      await _createCommentsTable(db);
    }

    if (oldVersion < 4) {
      await _createUsersTable(db);
      await _createNewsTable(db);
      await _createSessionTable(db);

      await db.execute('ALTER TABLE inspections ADD COLUMN userId INTEGER');

      // Database versi 3 membuat tabel comments tanpa userId.
      if (oldVersion >= 3) {
        await db.execute('ALTER TABLE comments ADD COLUMN userId INTEGER');
      }

      await _createIndexes(db);

      // Database lama belum punya berita: tanam berita awal sekali di sini
      // agar penghapusan berita oleh admin tidak ditimpa ulang saat restart.
      await _seedInitialNews(db);
    }
  }
}
