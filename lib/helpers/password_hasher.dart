import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

class PasswordHasher {
  PasswordHasher._();

  static const int _iterations = 1000;

  static String generateSalt([int byteLength = 16]) {
    final random = Random.secure();
    final bytes = List<int>.generate(byteLength, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  static String hash(String password, String salt) {
    List<int> digest = utf8.encode('$salt:$password');

    for (var i = 0; i < _iterations; i++) {
      digest = sha256.convert(digest).bytes;
    }

    return base64Url.encode(digest);
  }

  static bool verify({
    required String password,
    required String salt,
    required String expectedHash,
  }) {
    final actual = hash(password, salt);

    if (actual.length != expectedHash.length) return false;

    var difference = 0;
    for (var i = 0; i < actual.length; i++) {
      difference |= actual.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }

    return difference == 0;
  }
}
