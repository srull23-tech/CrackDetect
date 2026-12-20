import 'package:flutter_test/flutter_test.dart';

import 'package:crackdetectapp/helpers/auth_validators.dart';

void main() {
  group('AuthValidators.username', () {
    test('menolak kosong, terlalu pendek, dan karakter tidak valid', () {
      expect(AuthValidators.username(''), isNotNull);
      expect(AuthValidators.username('ab'), isNotNull);
      expect(AuthValidators.username('ab cd'), isNotNull);
      expect(AuthValidators.username('nama@email.com'), isNotNull);
      expect(AuthValidators.username('a' * 21), isNotNull);
    });

    test('menerima username valid', () {
      expect(AuthValidators.username('budi_01'), isNull);
      expect(AuthValidators.username('AdminCrack'), isNull);
    });
  });

  group('AuthValidators.email', () {
    test('menolak email kosong atau format salah', () {
      expect(AuthValidators.email(''), isNotNull);
      expect(AuthValidators.email('budi'), isNotNull);
      expect(AuthValidators.email('budi@email'), isNotNull);
      expect(AuthValidators.email('budi @email.com'), isNotNull);
    });

    test('menerima email valid', () {
      expect(AuthValidators.email('budi@email.com'), isNull);
      expect(AuthValidators.email('admin@crackdetect.app'), isNull);
    });
  });

  group('AuthValidators.password', () {
    test('mode daftar mewajibkan minimal 6 karakter', () {
      expect(AuthValidators.password(''), isNotNull);
      expect(AuthValidators.password('12345'), isNotNull);
      expect(AuthValidators.password('123456'), isNull);
    });

    test('mode login hanya mengecek password terisi', () {
      expect(AuthValidators.password('', forLogin: true), isNotNull);
      expect(AuthValidators.password('1', forLogin: true), isNull);
    });
  });

  test('konfirmasi password harus sama', () {
    expect(AuthValidators.confirmPassword('', 'rahasia'), isNotNull);
    expect(AuthValidators.confirmPassword('rahasia1', 'rahasia'), isNotNull);
    expect(AuthValidators.confirmPassword('rahasia', 'rahasia'), isNull);
  });

  test('identifier login wajib diisi', () {
    expect(AuthValidators.identifier(''), isNotNull);
    expect(AuthValidators.identifier('  '), isNotNull);
    expect(AuthValidators.identifier('budi'), isNull);
    expect(AuthValidators.identifier('budi@email.com'), isNull);
  });
}
