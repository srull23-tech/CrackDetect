import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:crackdetectapp/model/hasil_deteksi.dart';
import 'package:crackdetectapp/model/inspection.dart';
import 'package:crackdetectapp/ui/akun/login_page.dart';
import 'package:crackdetectapp/ui/berita/berita_form.dart';
import 'package:crackdetectapp/ui/riwayat/riwayat_form.dart';
import 'package:crackdetectapp/ui/scan/hasil_scan_page.dart';
import 'package:crackdetectapp/ui/scan/kartu_hasil.dart';
import 'package:crackdetectapp/ui/scan/scan_page.dart';
import 'package:crackdetectapp/ui/tentang/komentar_form.dart';
import 'package:crackdetectapp/widget/tema.dart';

Widget aplikasi(Widget halaman) => MaterialApp(theme: temaAplikasi(), home: halaman);

void main() {
  testWidgets('Login dan daftar dapat dibuka pada layar HP kecil', (tester) async {
    await tester.binding.setSurfaceSize(const Size(340, 680));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(aplikasi(const LoginPage()));
    await tester.tap(find.text('Isi'));
    await tester.pump();
    expect(find.text('admin'), findsOneWidget);
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Buat Akun Baru'), findsOneWidget);
    await tester.tap(find.text('Daftar & Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Username wajib diisi.'), findsOneWidget);
    expect(find.text('Email wajib diisi.'), findsOneWidget);
  });

  testWidgets('Kamera dan galeri tersedia. Deteksi perlu foto.', (tester) async {
    await tester.pumpWidget(aplikasi(const ScanPage()));
    expect(find.text('Ambil dari Kamera'), findsOneWidget);
    expect(find.text('Pilih dari Galeri'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Proses Deteksi'), 240);
    await tester.pumpAndSettle();
    final tombol = tester.widget<ElevatedButton>(find.bySubtype<ElevatedButton>());
    expect(tombol.onPressed, isNull);
  });

  testWidgets('Kartu hasil menampilkan skor dan label dari server', (tester) async {
    const data = HasilDeteksi(label: 'Positive', skor: 93.5);
    await tester.pumpWidget(aplikasi(const Scaffold(body: KartuHasil(hasil: data))));
    expect(find.text('Positive'), findsOneWidget);
    expect(find.text('Skor model: 93,50%'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });

  testWidgets('Gagal lalu coba lagi. Simpan aktif setelah ada hasil.', (tester) async {
    final foto = File('android/app/src/main/res/mipmap-mdpi/ic_launcher.png');
    int panggilan = 0;
    final client = MockClient((request) async {
      panggilan++;
      if (panggilan == 1) return http.Response('Gagal', 503);
      return http.Response('{"label":"Negative","confidence":88.2}', 200);
    });
    await tester.binding.setSurfaceSize(const Size(400, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Future<void> tungguJawaban() async {
      for (int i = 0; i < 60; i++) {
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty) return;
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await tester.pump(const Duration(milliseconds: 30));
      }
    }

    await http.runWithClient(() async {
      await tester.pumpWidget(aplikasi(HasilScanPage(foto: foto)));
      final simpan = find.bySubtype<ElevatedButton>();
      expect(tester.widget<ElevatedButton>(simpan).onPressed, isNull);
      await tungguJawaban();
      expect(find.text('Coba Lagi'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(simpan).onPressed, isNull);
      await tester.tap(find.text('Coba Lagi'));
      await tester.pump();
      await tungguJawaban();
      expect(find.text('Negative'), findsOneWidget);
      expect(find.text('Skor model: 88,20%'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(simpan).onPressed, isNotNull);
      await tester.tap(simpan);
      await tester.pump();
      expect(find.text('Nama pemeriksaan wajib diisi.'), findsOneWidget);
      expect(panggilan, 2);
    }, () => client);
  });

  testWidgets('Form berita dapat menambah dan menghapus bagian', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(aplikasi(const BeritaForm()));
    final tambah = find.text('Tambah Bagian');
    await tester.ensureVisible(tambah);
    await tester.pumpAndSettle();
    await tester.tap(tambah);
    await tester.pumpAndSettle();
    expect(find.text('Bagian 2'), findsOneWidget);
    final hapus = find.byTooltip('Hapus bagian').first;
    await tester.ensureVisible(hapus);
    await tester.pumpAndSettle();
    await tester.tap(hapus);
    await tester.pumpAndSettle();
    expect(find.text('Bagian 2'), findsNothing);
    expect(find.text('Bagian 1'), findsOneWidget);
  });

  testWidgets('Edit riwayat hanya mengganti nama dan catatan', (tester) async {
    const asal = Inspection(
      id: 8,
      userId: 2,
      name: 'A',
      date: '2026-10-01',
      notes: 'Lama',
      imagePath: 'dinding.jpg',
      resultLabel: 'Negative',
      confidence: 80,
    );
    Inspection? hasil;
    await tester.pumpWidget(
      aplikasi(
        Scaffold(
          body: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () async {
                  hasil = await showDialog<Inspection>(
                    context: context,
                    builder: (_) => const RiwayatForm(data: asal),
                  );
                },
                child: const Text('Ubah'),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ubah'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Dinding A');
    await tester.enterText(find.byType(TextFormField).last, 'Baru');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(hasil!.name, 'Dinding A');
    expect(hasil!.notes, 'Baru');
    expect(hasil!.id, asal.id);
    expect(hasil!.userId, asal.userId);
    expect(hasil!.imagePath, asal.imagePath);
    expect(hasil!.resultLabel, asal.resultLabel);
    expect(hasil!.confidence, asal.confidence);
  });

  testWidgets('Bintang komentar mengikuti pilihan pengguna', (tester) async {
    await tester.pumpWidget(aplikasi(Scaffold(body: KomentarForm(selesai: () {}))));
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));
    await tester.tap(find.byTooltip('3 bintang'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
    expect(find.byIcon(Icons.star_border_rounded), findsNWidgets(2));
  });
}
