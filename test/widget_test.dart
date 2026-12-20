import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crackdetectapp/ui/akun/login_page.dart';

void main() {
  testWidgets('Halaman login tampil dan memvalidasi input kosong', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.text('Masuk ke Akun'), findsOneWidget);
    expect(find.text('Email atau Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    final loginButton = find.widgetWithText(ElevatedButton, 'Masuk');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pump();

    expect(find.text('Email atau username wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);
  });
}
