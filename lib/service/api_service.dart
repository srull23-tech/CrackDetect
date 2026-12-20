import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../model/hasil_deteksi.dart';

class ApiService {
  // Emulator Android mengakses laptop lewat 10.0.2.2.
  // Untuk HP, ganti alamat ini dengan IPv4 laptop atau gunakan --dart-define.
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8000/predict',
  );

  static Future<HasilDeteksi> prediksiRetakan(File foto, {String url = baseUrl}) async {
    // Server Joblib menerima foto pada kolom multipart bernama "file".
    final request = http.MultipartRequest('POST', Uri.parse(url));
    request.files.add(await http.MultipartFile.fromPath('file', foto.path));

    const batas = Duration(seconds: 15);
    final jawaban = await request.send().timeout(batas);
    final response = await http.Response.fromStream(jawaban).timeout(batas);
    if (response.statusCode != 200) {
      throw Exception('Server deteksi mengembalikan status ${response.statusCode}.');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Format jawaban server tidak sesuai.');
    }
    return HasilDeteksi.fromJson(data);
  }
}
