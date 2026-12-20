import 'dart:io';

import '../helpers/auth_validators.dart';
import '../helpers/database_helper.dart';
import '../helpers/password_hasher.dart';
import '../model/app_user.dart';
import 'app_events.dart';
import 'riwayat_service.dart';

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const String defaultAdminUsername = 'admin';
  static const String defaultAdminEmail = 'admin@crackdetect.app';
  static const String defaultAdminPassword = 'admin123';

  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;

  bool get isAdmin => _currentUser?.isAdmin ?? false;

  /// Menyiapkan database, akun admin bawaan, data berita awal,
  /// lalu memulihkan sesi login terakhir.
  Future<void> bootstrap() async {
    final admin = await _ensureAdminAccount();

    // Data dari versi lama belum memiliki userId.
    await DatabaseHelper.instance.claimOrphanRecords(admin.id);

    await restoreSession();
  }

  Future<AppUser> _ensureAdminAccount() async {
    final db = DatabaseHelper.instance;

    final existingAdmin = await db.getFirstAdmin();
    if (existingAdmin != null) return existingAdmin;

    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hash(defaultAdminPassword, salt);

    final id = await db.insertUser(
      username: defaultAdminUsername,
      email: defaultAdminEmail,
      passwordHash: hash,
      passwordSalt: salt,
      role: 'admin',
    );

    final admin = await db.getUserById(id);
    if (admin == null) {
      throw const AuthException('Gagal menyiapkan akun admin.');
    }

    return admin;
  }

  Future<void> restoreSession() async {
    final db = DatabaseHelper.instance;
    final userId = await db.getSessionUserId();

    if (userId == null) {
      _currentUser = null;
      return;
    }

    final user = await db.getUserById(userId);

    if (user == null) {
      await db.clearSession();
      _currentUser = null;
      return;
    }

    _currentUser = user;
  }

  // Saat mengedit profil, username dan email sendiri tetap boleh dipakai.
  Future<void> _cekDuplikat(
    String cleanUsername,
    String cleanEmail, {
    int? idSendiri,
  }) async {
    final db = DatabaseHelper.instance;
    final usernameOwner = await db.getUserByUsername(cleanUsername);
    if (usernameOwner != null && usernameOwner.id != idSendiri) {
      throw const AuthException('Username sudah digunakan.');
    }

    final emailOwner = await db.getUserByEmail(cleanEmail);
    if (emailOwner != null && emailOwner.id != idSendiri) {
      throw const AuthException('Email sudah terdaftar.');
    }
  }

  Future<AppUser> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final cleanUsername = username.trim();
    final cleanEmail = email.trim().toLowerCase();

    final validationError =
        AuthValidators.username(cleanUsername) ??
        AuthValidators.email(cleanEmail) ??
        AuthValidators.password(password);

    if (validationError != null) {
      throw AuthException(validationError);
    }

    final db = DatabaseHelper.instance;
    await _cekDuplikat(cleanUsername, cleanEmail);

    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hash(password, salt);

    int userId;
    try {
      userId = await db.insertUser(
        username: cleanUsername,
        email: cleanEmail,
        passwordHash: hash,
        passwordSalt: salt,
        role: 'user',
      );
    } catch (_) {
      throw const AuthException('Username atau email sudah digunakan.');
    }

    final user = await db.getUserById(userId);
    if (user == null) {
      throw const AuthException('Gagal membuat akun. Silakan coba lagi.');
    }

    await db.saveSession(user.id);
    _currentUser = user;

    return user;
  }

  /// Login menggunakan email ATAU username.
  Future<AppUser> login({required String identifier, required String password}) async {
    final cleanIdentifier = identifier.trim();

    if (cleanIdentifier.isEmpty || password.isEmpty) {
      throw const AuthException('Email/username dan password wajib diisi.');
    }

    final db = DatabaseHelper.instance;
    final record = await db.getUserRecordByIdentifier(cleanIdentifier);

    const invalidMessage = 'Email/username atau password salah.';

    if (record == null) {
      throw const AuthException(invalidMessage);
    }

    final salt = (record['passwordSalt'] as String?) ?? '';
    final expectedHash = (record['passwordHash'] as String?) ?? '';

    final isValid = PasswordHasher.verify(
      password: password,
      salt: salt,
      expectedHash: expectedHash,
    );

    if (!isValid) {
      throw const AuthException(invalidMessage);
    }

    final user = AppUser.fromMap(record);
    await db.saveSession(user.id);
    _currentUser = user;

    return user;
  }

  Future<void> logout() async {
    await DatabaseHelper.instance.clearSession();
    _currentUser = null;
  }

  Future<AppUser> updateProfile({required String username, required String email}) async {
    final current = _currentUser;
    if (current == null) {
      throw const AuthException('Sesi berakhir. Silakan masuk kembali.');
    }

    final cleanUsername = username.trim();
    final cleanEmail = email.trim().toLowerCase();

    final validationError =
        AuthValidators.username(cleanUsername) ?? AuthValidators.email(cleanEmail);

    if (validationError != null) {
      throw AuthException(validationError);
    }

    final db = DatabaseHelper.instance;

    await _cekDuplikat(cleanUsername, cleanEmail, idSendiri: current.id);

    await db.updateUserProfile(
      userId: current.id,
      username: cleanUsername,
      email: cleanEmail,
      updatedAt: DateTime.now().toIso8601String(),
    );

    final updated = await db.getUserById(current.id);
    if (updated == null) {
      throw const AuthException('Akun tidak ditemukan.');
    }

    _currentUser = updated;
    AppEvents.instance.notifyProfileChanged();
    return updated;
  }

  Future<void> _cekPassword(int id, String password, String pesan) async {
    final db = DatabaseHelper.instance;
    final record = await db.getUserRecordById(id);

    if (record == null) {
      throw const AuthException('Akun tidak ditemukan.');
    }

    final isValid = PasswordHasher.verify(
      password: password,
      salt: (record['passwordSalt'] as String?) ?? '',
      expectedHash: (record['passwordHash'] as String?) ?? '',
    );

    if (!isValid) {
      throw AuthException(pesan);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final current = _currentUser;
    if (current == null) {
      throw const AuthException('Sesi berakhir. Silakan masuk kembali.');
    }

    final validationError = AuthValidators.password(newPassword);
    if (validationError != null) {
      throw AuthException(validationError);
    }

    if (currentPassword.isEmpty) {
      throw const AuthException('Password saat ini wajib diisi.');
    }

    if (currentPassword == newPassword) {
      throw const AuthException('Password baru harus berbeda dari password saat ini.');
    }

    final db = DatabaseHelper.instance;
    await _cekPassword(current.id, currentPassword, 'Password saat ini salah.');

    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hash(newPassword, salt);

    await db.updateUserPassword(
      userId: current.id,
      passwordHash: hash,
      passwordSalt: salt,
      updatedAt: DateTime.now().toIso8601String(),
    );
  }

  Future<void> deleteAccount({required String password}) async {
    final current = _currentUser;
    if (current == null) {
      throw const AuthException('Sesi berakhir. Silakan masuk kembali.');
    }

    if (current.isAdmin) {
      throw const AuthException(
        'Akun admin tidak dapat dihapus agar pengelolaan berita tetap berjalan.',
      );
    }

    final db = DatabaseHelper.instance;
    await _cekPassword(current.id, password, 'Password salah.');

    final inspections = await RiwayatService.milikUser(current.id);

    await db.deleteUserAccount(current.id);

    // Hapus file foto milik pengguna setelah data database terhapus.
    for (final inspection in inspections) {
      if (inspection.imagePath.isEmpty) continue;

      try {
        final file = File(inspection.imagePath);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {
        // Abaikan kegagalan penghapusan file lokal.
      }
    }

    _currentUser = null;
  }
}
