import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../model/app_user.dart';
import 'skema_database.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('crackdetect.db');
    return _database!;
  }

  /// Menutup koneksi database (misalnya dipakai saat pengujian).
  Future<void> close() async {
    final db = _database;
    if (db == null) return;

    await db.close();
    _database = null;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return openDatabase(
      path,
      version: 4,
      onCreate: SkemaDatabase.buat,
      onUpgrade: SkemaDatabase.perbarui,
    );
  }

  // Data akun dan sesi login.
  Future<int> insertUser({
    required String username,
    required String email,
    required String passwordHash,
    required String passwordSalt,
    String role = 'user',
    String? createdAt,
  }) async {
    final db = await database;

    return await db.insert('users', {
      'username': username,
      'email': email,
      'passwordHash': passwordHash,
      'passwordSalt': passwordSalt,
      'role': role,
      'createdAt': createdAt ?? DateTime.now().toIso8601String(),
      'updatedAt': null,
    });
  }

  Future<AppUser?> _cariUser(String kondisi, Object nilai) async {
    final db = await database;
    final baris = await db.query('users', where: kondisi, whereArgs: [nilai], limit: 1);
    if (baris.isEmpty) return null;
    return AppUser.fromMap(baris.first);
  }

  Future<AppUser?> getUserById(int id) => _cariUser('id = ?', id);
  Future<AppUser?> getUserByUsername(String username) =>
      _cariUser('username = ?', username);
  Future<AppUser?> getUserByEmail(String email) => _cariUser('email = ?', email);

  /// Mencari akun berdasarkan email ATAU username (tidak peka huruf besar/kecil).
  Future<Map<String, dynamic>?> getUserRecordByIdentifier(String identifier) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'username = ? OR email = ?',
      whereArgs: [identifier, identifier],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return result.first;
  }

  Future<Map<String, dynamic>?> getUserRecordById(int id) async {
    final db = await database;

    final result = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);

    if (result.isEmpty) return null;

    return result.first;
  }

  Future<AppUser?> getFirstAdmin() async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'role = ?',
      whereArgs: ['admin'],
      orderBy: 'id ASC',
      limit: 1,
    );

    if (result.isEmpty) return null;

    return AppUser.fromMap(result.first);
  }

  Future<int> updateUserProfile({
    required int userId,
    required String username,
    required String email,
    required String updatedAt,
  }) async {
    final db = await database;

    return await db.update(
      'users',
      {'username': username, 'email': email, 'updatedAt': updatedAt},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> updateUserPassword({
    required int userId,
    required String passwordHash,
    required String passwordSalt,
    required String updatedAt,
  }) async {
    final db = await database;

    return await db.update(
      'users',
      {'passwordHash': passwordHash, 'passwordSalt': passwordSalt, 'updatedAt': updatedAt},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// Menghapus akun beserta data miliknya dalam satu transaksi.
  Future<void> deleteUserAccount(int userId) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete('inspections', where: 'userId = ?', whereArgs: [userId]);
      await txn.delete('comments', where: 'userId = ?', whereArgs: [userId]);
      await txn.update(
        'news',
        {'authorId': null},
        where: 'authorId = ?',
        whereArgs: [userId],
      );
      await txn.delete('session', where: 'userId = ?', whereArgs: [userId]);
      await txn.delete('users', where: 'id = ?', whereArgs: [userId]);
    });
  }

  Future<void> saveSession(int userId) async {
    final db = await database;

    await db.insert('session', {
      'id': 1,
      'userId': userId,
      'createdAt': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int?> getSessionUserId() async {
    final db = await database;

    final result = await db.query('session', where: 'id = ?', whereArgs: [1], limit: 1);

    if (result.isEmpty) return null;

    return result.first['userId'] as int?;
  }

  Future<void> clearSession() async {
    final db = await database;

    await db.delete('session');
  }

  /// Data lama (sebelum ada akun) dijadikan milik akun admin.
  Future<void> claimOrphanRecords(int userId) async {
    final db = await database;

    await db.update('inspections', {'userId': userId}, where: 'userId IS NULL');
    await db.update('comments', {'userId': userId}, where: 'userId IS NULL');
    await db.update('news', {'authorId': userId}, where: 'authorId IS NULL');
  }
}
