import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:crackdetectapp/model/hasil_deteksi.dart';
import 'package:crackdetectapp/service/api_service.dart';

void main() {
  test('Probabilitas baru didahulukan, persen lama tetap diterima', () {
    final baru = HasilDeteksi.fromJson({
      'label': 'Positive',
      'raw_probability': 0.925,
      'confidence': 10,
    });
    expect(baru.retak, isTrue);
    expect(baru.skor, 92.5);
    final lama = HasilDeteksi.fromJson({'label': 'Negative', 'confidence': 87});
    expect(lama.skor, 87);
    expect(lama.retak, isFalse);
    expect(
      HasilDeteksi.fromJson({
        'label': 'Positive',
        'raw_probability': 2,
        'confidence': 82,
      }).skor,
      82,
    );
    expect(HasilDeteksi.fromJson({'label': 'Negative', 'raw_probability': 0}).skor, 0);
    expect(HasilDeteksi.fromJson({'label': 'Negative', 'raw_probability': 1}).skor, 100);
  });

  test('Tidak mengarang label atau persentase yang hilang', () {
    expect(() => HasilDeteksi.fromJson({'error': 'Foto gagal dibaca'}), throwsException);
    expect(() => HasilDeteksi.fromJson({'label': ' '}), throwsFormatException);
    expect(() => HasilDeteksi.fromJson({'confidence': 89}), throwsFormatException);
    final lain = HasilDeteksi.fromJson({'label': 'Tidak diketahui', 'confidence': -1});
    expect(lain.skor, isNull);
    expect(lain.retak, isNull);
    expect(formatSkor(92.5), '92,50%');
    expect(formatSkor(0.001), '<0,01%');
    expect(formatSkor(99.999), '>99,99%');
  });

  test('POST /predict membawa isi foto asli di kolom file', () async {
    // Server uji lokal, tanpa memanggil atau mengganti model Joblib.
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final folder = await Directory.systemTemp.createTemp('cek_scan_');
    addTearDown(() async {
      await server.close(force: true);
      await folder.delete(recursive: true);
    });
    final foto = File('${folder.path}/beton.jpg');
    await foto.writeAsBytes([255, 216, 97, 98, 99, 255, 217]);
    final url = 'http://127.0.0.1:${server.port}/predict';
    final selesai = server.first.then((request) async {
      final body = await latin1.decoder.bind(request).join();
      request.response.headers.contentType = ContentType.json;
      request.response.write('{"label":"Positive","raw_probability":0.73}');
      await request.response.close();
      expect(request.method, 'POST');
      expect(request.uri.path, '/predict');
      expect(request.headers.contentType?.mimeType, 'multipart/form-data');
      expect(body, contains('name="file"; filename="beton.jpg"'));
      expect(body, contains(latin1.decode(await foto.readAsBytes())));
    });
    final hasil = await ApiService.prediksiRetakan(foto, url: url);
    await selesai;
    expect(hasil.label, 'Positive');
    expect(hasil.skor, 73);
  });
}
