import 'package:flutter_test/flutter_test.dart';

import 'package:crackdetectapp/helpers/password_hasher.dart';

void main() {
  test('hash password konsisten dan bisa diverifikasi', () {
    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hash('rahasia123', salt);

    expect(hash, isNotEmpty);
    expect(
      PasswordHasher.verify(password: 'rahasia123', salt: salt, expectedHash: hash),
      isTrue,
    );
    expect(
      PasswordHasher.verify(password: 'salah', salt: salt, expectedHash: hash),
      isFalse,
    );
  });

  test('salt berbeda menghasilkan hash berbeda untuk password sama', () {
    final salt1 = PasswordHasher.generateSalt();
    final salt2 = PasswordHasher.generateSalt();

    expect(salt1, isNot(salt2));
    expect(
      PasswordHasher.hash('rahasia123', salt1),
      isNot(PasswordHasher.hash('rahasia123', salt2)),
    );
  });
}
