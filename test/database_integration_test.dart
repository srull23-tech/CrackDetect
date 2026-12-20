import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:crackdetectapp/helpers/database_helper.dart';
import 'package:crackdetectapp/model/hasil_deteksi.dart';
import 'package:crackdetectapp/model/inspection.dart';
import 'package:crackdetectapp/model/news.dart';
import 'package:crackdetectapp/service/auth_service.dart';
import 'package:crackdetectapp/service/berita_service.dart';
import 'package:crackdetectapp/service/komentar_service.dart';
import 'package:crackdetectapp/service/riwayat_service.dart';

Future<File> _databaseFile() async {
  final dbPath = await databaseFactory.getDatabasesPath();
  return File(p.join(dbPath, 'crackdetect.db'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    final file = await _databaseFile();
    if (await file.exists()) {
      await file.delete();
    }
  });

  tearDown(() async {
    if (AuthService.instance.isLoggedIn) {
      await AuthService.instance.logout();
    }

    await DatabaseHelper.instance.close();

    final file = await _databaseFile();
    if (await file.exists()) {
      await file.delete();
    }
  });

  test('Simpan dan hapus hasil deteksi tanpa menghapus foto asal', () async {
    final folder = await Directory.systemTemp.createTemp('riwayat_test_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async => folder.path);
    addTearDown(() async {
      messenger.setMockMethodCallHandler(channel, null);
      await folder.delete(recursive: true);
    });

    await AuthService.instance.bootstrap();
    final admin = await DatabaseHelper.instance.getFirstAdmin();
    final foto = File(p.join(folder.path, 'asli.jpg'));
    await foto.writeAsBytes([10, 20, 30]);
    final hasil = HasilDeteksi.fromJson({'label': 'Positive', 'raw_probability': 0.75});
    await RiwayatService.simpanHasil(
      foto: foto,
      hasil: hasil,
      userId: admin!.id,
      nama: 'Kolom A',
      catatan: 'Lantai 1',
    );
    final data = (await RiwayatService.milikUser(admin.id)).single;
    expect(data.resultLabel, 'Positive');
    expect(data.confidence, 75.0);
    expect(data.name, 'Kolom A');
    expect(data.notes, 'Lantai 1');
    expect(data.imagePath, isNot(foto.path));
    expect(await File(data.imagePath).readAsBytes(), [10, 20, 30]);
    await RiwayatService.hapusDenganFoto(data);
    expect(await RiwayatService.jumlah(admin.id), 0);
    expect(await foto.exists(), isTrue);
    expect(await File(data.imagePath).exists(), isFalse);
  });

  test('bootstrap membuat admin, berita awal, dan CRUD berita lengkap', () async {
    await AuthService.instance.bootstrap();

    final db = DatabaseHelper.instance;
    final admin = await db.getFirstAdmin();

    expect(admin, isNotNull);
    expect(admin!.username, AuthService.defaultAdminUsername);
    expect(admin.isAdmin, isTrue);

    // Login admin memakai username bawaan.
    await AuthService.instance.login(
      identifier: AuthService.defaultAdminUsername,
      password: AuthService.defaultAdminPassword,
    );

    // Seed berita awal (Read).
    var articles = await BeritaService.semua();
    expect(articles.length, 5);
    expect(articles.first.title, 'Mengenal Jenis Retakan pada Beton');
    expect(articles.first.authorName, 'admin');
    expect(articles.first.sections.length, 3);
    expect(articles.first.iconKey, 'foundation');

    // Create.
    final now = DateTime.now().toIso8601String();
    final newId = await BeritaService.tambah(
      NewsArticle(
        title: 'Berita Baru',
        category: 'Tips',
        description: 'Deskripsi berita baru.',
        imageUrl: 'https://example.com/gambar.jpg',
        iconKey: 'tips',
        readTime: '3 menit',
        sections: const [ArticleSection(title: 'Bagian Pertama', body: 'Isi pertama.')],
        authorId: admin.id,
        createdAt: now,
      ),
    );

    final created = await BeritaService.detail(newId);
    expect(created, isNotNull);
    expect(created!.title, 'Berita Baru');
    expect(created.authorName, 'admin');
    expect(created.sections.single.body, 'Isi pertama.');

    articles = await BeritaService.semua();
    expect(articles.length, 6);
    expect(articles.first.id, newId);

    // Update.
    final updatedAt = DateTime.now().toIso8601String();
    await BeritaService.ubah(
      NewsArticle(
        id: newId,
        title: 'Berita Diperbarui',
        category: 'Edukasi',
        description: created.description,
        imageUrl: created.imageUrl,
        iconKey: 'check',
        readTime: '4 menit',
        sections: const [
          ArticleSection(title: 'Bagian Baru', body: 'Isi baru.'),
          ArticleSection(title: 'Bagian Kedua', body: 'Isi kedua.'),
        ],
        authorId: created.authorId,
        createdAt: created.createdAt,
        updatedAt: updatedAt,
      ),
    );

    final updated = await BeritaService.detail(newId);
    expect(updated, isNotNull);
    expect(updated!.title, 'Berita Diperbarui');
    expect(updated.category, 'Edukasi');
    expect(updated.readTime, '4 menit');
    expect(updated.sections.length, 2);
    expect(updated.sections.first.title, 'Bagian Baru');
    expect(updated.createdAt, created.createdAt);
    expect(updated.updatedAt, updatedAt);
    expect(await BeritaService.jumlah(), 6);

    // Delete.
    await BeritaService.hapus(newId);
    expect(await BeritaService.detail(newId), isNull);
    expect(await BeritaService.jumlah(), 5);

    // Admin bawaan tidak boleh dihapus.
    await expectLater(
      AuthService.instance.deleteAccount(password: AuthService.defaultAdminPassword),
      throwsA(isA<AuthException>()),
    );
  });

  test('register lalu login memakai username atau email', () async {
    await AuthService.instance.bootstrap();

    final user = await AuthService.instance.register(
      username: 'budi',
      email: 'budi@email.com',
      password: 'rahasia123',
    );

    expect(user.role, 'user');
    expect(AuthService.instance.isLoggedIn, isTrue);
    expect(await DatabaseHelper.instance.getSessionUserId(), user.id);

    // Password tidak disimpan sebagai plaintext.
    final record = await DatabaseHelper.instance.getUserRecordById(user.id);
    expect(record, isNotNull);
    expect(record!['passwordHash'], isNot('rahasia123'));
    expect((record['passwordSalt'] as String).isNotEmpty, isTrue);

    await AuthService.instance.logout();
    expect(AuthService.instance.isLoggedIn, isFalse);
    expect(await DatabaseHelper.instance.getSessionUserId(), isNull);

    // Login dengan username.
    final byUsername = await AuthService.instance.login(
      identifier: 'budi',
      password: 'rahasia123',
    );
    expect(byUsername.id, user.id);

    await AuthService.instance.logout();

    // Login dengan email (tidak peka huruf besar/kecil).
    final byEmail = await AuthService.instance.login(
      identifier: 'BUDI@email.com',
      password: 'rahasia123',
    );
    expect(byEmail.id, user.id);

    // Password salah ditolak.
    await expectLater(
      AuthService.instance.login(identifier: 'budi', password: 'salah'),
      throwsA(isA<AuthException>()),
    );

    // Login dengan identifier yang tidak ada ditolak.
    await expectLater(
      AuthService.instance.login(identifier: 'tidakada', password: 'x'),
      throwsA(isA<AuthException>()),
    );

    // Username & email duplikat ditolak.
    await expectLater(
      AuthService.instance.register(
        username: 'BUDI',
        email: 'lain@email.com',
        password: 'rahasia123',
      ),
      throwsA(isA<AuthException>()),
    );
    await expectLater(
      AuthService.instance.register(
        username: 'lain',
        email: 'budi@email.com',
        password: 'rahasia123',
      ),
      throwsA(isA<AuthException>()),
    );

    // Validasi input.
    await expectLater(
      AuthService.instance.register(username: 'ab', email: 'bukan-email', password: '123'),
      throwsA(isA<AuthException>()),
    );
  });

  test('update profil, ubah password, dan hapus akun beserta datanya', () async {
    await AuthService.instance.bootstrap();

    final user = await AuthService.instance.register(
      username: 'andi',
      email: 'andi@email.com',
      password: 'rahasia123',
    );

    final db = DatabaseHelper.instance;

    // Update profil.
    final updated = await AuthService.instance.updateProfile(
      username: 'andi_baru',
      email: 'andi.baru@email.com',
    );
    expect(updated.username, 'andi_baru');
    expect(updated.email, 'andi.baru@email.com');
    expect(AuthService.instance.currentUser!.username, 'andi_baru');

    // Username milik akun lain tidak boleh dipakai.
    await AuthService.instance.logout();
    await AuthService.instance.register(
      username: 'oranglain',
      email: 'oranglain@email.com',
      password: 'rahasia123',
    );
    await AuthService.instance.logout();
    await AuthService.instance.login(identifier: 'andi_baru', password: 'rahasia123');
    await expectLater(
      AuthService.instance.updateProfile(
        username: 'oranglain',
        email: 'andi.baru@email.com',
      ),
      throwsA(isA<AuthException>()),
    );

    // Ubah password.
    await expectLater(
      AuthService.instance.changePassword(
        currentPassword: 'salah',
        newPassword: 'baru12345',
      ),
      throwsA(isA<AuthException>()),
    );

    await AuthService.instance.changePassword(
      currentPassword: 'rahasia123',
      newPassword: 'baru12345',
    );

    await AuthService.instance.logout();

    await expectLater(
      AuthService.instance.login(identifier: 'andi_baru', password: 'rahasia123'),
      throwsA(isA<AuthException>()),
    );

    await AuthService.instance.login(
      identifier: 'andi.baru@email.com',
      password: 'baru12345',
    );

    // Data terkait pengguna.
    await RiwayatService.tambah(
      Inspection(
        name: 'Pemeriksaan Andi',
        imagePath: '',
        date: DateTime.now().toIso8601String(),
        notes: 'Catatan',
        userId: user.id,
      ),
    );
    await KomentarService.tambah(userId: user.id, rating: 4, message: 'Bagus');

    expect(await RiwayatService.jumlah(user.id), 1);
    expect((await KomentarService.semua()).first.username, 'andi_baru');

    // Hapus akun harus memakai password yang benar.
    await expectLater(
      AuthService.instance.deleteAccount(password: 'salah'),
      throwsA(isA<AuthException>()),
    );

    await AuthService.instance.deleteAccount(password: 'baru12345');

    expect(AuthService.instance.isLoggedIn, isFalse);
    expect(await db.getUserById(user.id), isNull);
    expect(await RiwayatService.milikUser(user.id), isEmpty);
    expect((await KomentarService.semua()).where((c) => c.userId == user.id), isEmpty);
    expect(await db.getSessionUserId(), isNull);

    // Akun lain tetap ada.
    expect(await db.getUserByUsername('oranglain'), isNotNull);
  });

  test('riwayat pemeriksaan terpisah per pengguna dan CRUD berjalan', () async {
    await AuthService.instance.bootstrap();

    final budi = await AuthService.instance.register(
      username: 'budi',
      email: 'budi@email.com',
      password: 'rahasia123',
    );

    final budiDate = DateTime.now().toIso8601String();
    final idBudi = await RiwayatService.tambah(
      Inspection(
        name: 'Beton Gedung A',
        imagePath: '',
        date: budiDate,
        notes: 'Catatan awal',
        resultLabel: 'Positive',
        confidence: 92.5,
        userId: budi.id,
      ),
    );

    await AuthService.instance.logout();

    final ani = await AuthService.instance.register(
      username: 'ani',
      email: 'ani@email.com',
      password: 'rahasia123',
    );

    final idAni = await RiwayatService.tambah(
      Inspection(
        name: 'Beton Gedung B',
        imagePath: '',
        date: DateTime.now().toIso8601String(),
        notes: 'Catatan Ani',
        userId: ani.id,
      ),
    );

    // Setiap pengguna hanya melihat riwayatnya sendiri.
    final budiInspections = await RiwayatService.milikUser(budi.id);
    final aniInspections = await RiwayatService.milikUser(ani.id);

    expect(budiInspections.map((item) => item.id), [idBudi]);
    expect(aniInspections.map((item) => item.id), [idAni]);
    expect(await RiwayatService.jumlah(budi.id), 1);
    expect(await RiwayatService.jumlah(ani.id), 1);

    // Read detail.
    final detail = await RiwayatService.detail(idBudi);
    expect(detail, isNotNull);
    expect(detail!.resultLabel, 'Positive');
    expect(detail.confidence, 92.5);
    expect(detail.userId, budi.id);

    // Update.
    await RiwayatService.ubah(
      Inspection(
        id: idBudi,
        name: 'Beton Gedung A Revisi',
        imagePath: detail.imagePath,
        date: detail.date,
        notes: 'Catatan baru',
        resultLabel: detail.resultLabel,
        confidence: detail.confidence,
        userId: detail.userId,
      ),
    );

    final updated = await RiwayatService.detail(idBudi);
    expect(updated!.name, 'Beton Gedung A Revisi');
    expect(updated.notes, 'Catatan baru');

    // Delete.
    await RiwayatService.hapus(idBudi);
    expect(await RiwayatService.detail(idBudi), isNull);
    expect(await RiwayatService.jumlah(budi.id), 0);

    // Riwayat pengguna lain tidak ikut terhapus.
    expect(await RiwayatService.jumlah(ani.id), 1);
  });

  test('komentar terhubung ke pengguna dan bisa diedit serta dihapus', () async {
    await AuthService.instance.bootstrap();

    final user = await AuthService.instance.register(
      username: 'citra',
      email: 'citra@email.com',
      password: 'rahasia123',
    );

    final id = await KomentarService.tambah(
      userId: user.id,
      rating: 5,
      message: 'Aplikasinya membantu.',
    );

    var comments = await KomentarService.semua();
    expect(comments.length, 1);
    expect(comments.first.username, 'citra');
    expect(comments.first.userId, user.id);
    expect(comments.first.rating, 5);
    expect(comments.first.isEdited, isFalse);

    await KomentarService.ubah(
      id: id,
      rating: 4,
      message: 'Aplikasinya membantu dan mudah dipakai.',
    );

    comments = await KomentarService.semua();
    expect(comments.first.rating, 4);
    expect(comments.first.message, contains('mudah dipakai'));
    expect(comments.first.isEdited, isTrue);

    await KomentarService.hapus(id);
    expect(await KomentarService.semua(), isEmpty);
  });

  test('migrasi database versi 3 mengklaim data lama untuk admin', () async {
    final file = await _databaseFile();
    await file.parent.create(recursive: true);

    // Buat database lama (versi 3) tanpa tabel users/news/session.
    final oldDb = await databaseFactory.openDatabase(
      file.path,
      options: OpenDatabaseOptions(
        version: 3,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE inspections (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              imagePath TEXT NOT NULL,
              date TEXT NOT NULL,
              notes TEXT NOT NULL,
              resultLabel TEXT,
              confidence REAL
            )
          ''');
          await db.execute('''
            CREATE TABLE comments (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              rating INTEGER NOT NULL,
              message TEXT NOT NULL,
              createdAt TEXT NOT NULL,
              updatedAt TEXT
            )
          ''');
        },
      ),
    );

    await oldDb.insert('inspections', {
      'name': 'Data Lama',
      'imagePath': '',
      'date': DateTime.now().toIso8601String(),
      'notes': 'Catatan lama',
      'resultLabel': 'Negative',
      'confidence': 88.0,
    });
    await oldDb.insert('comments', {
      'rating': 5,
      'message': 'Komentar lama',
      'createdAt': DateTime.now().toIso8601String(),
    });
    await oldDb.close();

    await AuthService.instance.bootstrap();

    final db = DatabaseHelper.instance;
    final admin = await db.getFirstAdmin();

    expect(admin, isNotNull);

    final inspections = await RiwayatService.semua();
    expect(inspections.length, 1);
    expect(inspections.first.name, 'Data Lama');
    expect(inspections.first.userId, admin!.id);

    final comments = await KomentarService.semua();
    expect(comments.length, 1);
    expect(comments.first.message, 'Komentar lama');
    expect(comments.first.userId, admin.id);
    expect(comments.first.username, 'admin');

    final news = await BeritaService.semua();
    expect(news.length, 5);
    expect(news.every((article) => article.authorId == admin.id), isTrue);
  });
}
