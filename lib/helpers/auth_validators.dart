class AuthValidators {
  AuthValidators._();

  static final RegExp _usernamePattern = RegExp(r'^[a-zA-Z0-9_]+$');
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? username(String? value) {
    final input = (value ?? '').trim();

    if (input.isEmpty) return 'Username wajib diisi.';
    if (input.length < 3) return 'Username minimal 3 karakter.';
    if (input.length > 20) return 'Username maksimal 20 karakter.';
    if (!_usernamePattern.hasMatch(input)) {
      return 'Username hanya boleh berisi huruf, angka, dan garis bawah (_).';
    }

    return null;
  }

  static String? email(String? value) {
    final input = (value ?? '').trim();

    if (input.isEmpty) return 'Email wajib diisi.';
    if (!_emailPattern.hasMatch(input)) return 'Format email tidak valid.';

    return null;
  }

  static String? password(String? value, {bool forLogin = false}) {
    final input = value ?? '';

    if (input.isEmpty) return 'Password wajib diisi.';
    if (forLogin) return null;
    if (input.length < 6) return 'Password minimal 6 karakter.';
    if (input.length > 64) return 'Password maksimal 64 karakter.';

    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if ((value ?? '').isEmpty) return 'Konfirmasi password wajib diisi.';
    if (value != password) return 'Konfirmasi password tidak sama.';

    return null;
  }

  static String? identifier(String? value) {
    final input = (value ?? '').trim();

    if (input.isEmpty) return 'Email atau username wajib diisi.';

    return null;
  }
}
