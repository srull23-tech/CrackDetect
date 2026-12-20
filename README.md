# CrackDetect • Kelompok 5

Aplikasi Flutter untuk memeriksa foto permukaan beton, menyimpan riwayat per pengguna, membaca berita edukasi, serta memberi komentar dan penilaian.

## Menjalankan aplikasi

Buka folder **crackdetectapp** yang berisi `pubspec.yaml` di Android Studio. Pilih emulator atau HP Android. Jalankan perintah berikut dari terminal project.

```sh
flutter pub get
flutter run
```

Untuk mencoba alur pengguna, pilih **Daftar**. Saat pertama kali database dibuat, aplikasi juga menyiapkan akun demo **admin** dengan kata sandi **admin123**. Gunakan tombol **Isi** untuk mencoba pengelolaan berita di kelas. Akun demo ini hanya untuk latihan. Jika data aplikasi lama masih digunakan, akun dan kata sandi yang sudah diubah tetap mengikuti database lama.

### Koneksi ke server deteksi

Jalankan server Python yang biasa dipakai oleh kelompok. Server, pemrosesan gambar, dan berkas model Joblib berada di luar project Flutter. Login, riwayat lokal, dan komentar bisa digunakan saat server belum aktif.

- Emulator Android memakai `http://10.0.2.2:8000/predict` secara bawaan.
- Pada HP fisik, pastikan HP dapat menjangkau server laptop. Ganti IP contoh di bawah dengan IPv4 laptop. Sertakan port dan jalur `/predict`.

```sh
flutter run --dart-define=API_URL=http://192.168.1.12:8000/predict
```

Jalankan ulang aplikasi setelah mengubah alamat. Jika ingin mengubah nilai bawaan untuk semua proses build, buka [api_service.dart](lib/service/api_service.dart) dan ubah `defaultValue`. Alamat HTTP tersebut ditujukan untuk pengujian di jaringan lokal.

## Mulai belajar dari satu foto

Buka [scan_page.dart](lib/ui/scan/scan_page.dart) dan cari teks **Proses Deteksi** di bagian `build()`. Baca `onPressed` untuk mengetahui fungsi yang dijalankan ketika tombol ditekan. Ikuti urutan berikut.

| Langkah | Fungsi yang dibaca | Apa yang terjadi |
| --- | --- | --- |
| 1. Pilih gambar | [ScanPage](lib/ui/scan/scan_page.dart) → `_pilihFoto()` | Kamera dan galeri memakai fungsi yang sama dengan sumber berbeda. Jika ada foto, `setState` memperbarui pratinjau. |
| 2. Buka hasil | `_bukaHasil()` | `Navigator.push` membuka halaman berikutnya dan membawa foto yang dipilih. |
| 3. Kirim foto | [HasilScanPage](lib/ui/scan/hasil_scan_page.dart) → `initState()` → `_deteksi()` | Saat halaman dibuka, aplikasi meminta prediksi satu kali. Mengetik catatan tidak mengirim ulang foto. |
| 4. Hubungi API | [ApiService](lib/service/api_service.dart) → `prediksiRetakan()` | Flutter mengirim HTTP POST dalam format multipart dengan nama kolom `file`, lalu membaca JSON dari server. |
| 5. Baca hasil | [HasilDeteksi](lib/model/hasil_deteksi.dart) → `fromJson()` | Label dan skor dari server menjadi satu objek Dart. [KartuHasil](lib/ui/scan/kartu_hasil.dart) menampilkannya. |
| 6. Simpan | `_simpan()` → [RiwayatService](lib/service/riwayat_service.dart) → `simpanHasil()` | Setelah nama dan sesi diperiksa, aplikasi menyalin foto ke folder aplikasi. SQLite menyimpan alamat salinan, nama, catatan, tanggal, hasil, skor, dan ID pengguna. |

### Contoh membaca jawaban API

Misalnya server mengirim data latihan berikut.

```json
{"label":"Positive","raw_probability":0.925}
```

Flutter menampilkan **Positive** dan **92,50%**. Nilai 0,925 dikalikan 100 untuk mengubah satuan. Jika API lama mengirim `confidence` sebesar 92,5, nilainya sudah berupa persen. Jika keduanya tersedia dan valid, aplikasi mendahulukan `raw_probability`.

Label tetap mengikuti keluaran server. Tampilan memakai tanda peringatan untuk `Positive`, tanda centang untuk `Negative`, dan keterangan netral untuk label lain. Skor yang tidak tersedia disembunyikan. Nilai yang membulat ke 100% ditampilkan sebagai `>99,99%` sesuai format versi awal.

Jika deteksi gagal atau label kosong, tombol **Simpan ke Riwayat** tetap nonaktif. Tekan **Coba Lagi** untuk mengirim ulang foto. Skor berlaku untuk foto yang dikirim. Kondisi struktur bangunan perlu dinilai secara terpisah.

## Hubungan dengan materi kuliah

| Materi | Contoh di aplikasi | Hal yang perlu dipahami |
| --- | --- | --- |
| Pertemuan 4 | [main.dart](lib/main.dart), [menu_utama.dart](lib/ui/menu_utama.dart) | `MaterialApp`, `Scaffold`, widget, dan perpindahan tab |
| Pertemuan 5–6 | [riwayat_page.dart](lib/ui/riwayat/riwayat_page.dart), [riwayat_item.dart](lib/ui/riwayat/riwayat_item.dart) | Satu halaman memuat daftar. Satu item menampilkan satu pemeriksaan dan membuka detail. |
| Pertemuan 7 | [riwayat_form.dart](lib/ui/riwayat/riwayat_form.dart), [berita_form.dart](lib/ui/berita/berita_form.dart) | Validasi input dan penyimpanan perubahan |
| Pertemuan 9 | [login_page.dart](lib/ui/akun/login_page.dart), [komponen.dart](lib/widget/komponen.dart) | Masuk ke akun dan menampilkan dialog konfirmasi sebelum menghapus data |
| Pertemuan 10–13 | [api_service.dart](lib/service/api_service.dart), [hasil_deteksi.dart](lib/model/hasil_deteksi.dart) | Request, respons JSON, dan penanganan kesalahan. Di aplikasi ini API dipakai untuk prediksi. CRUD berjalan di SQLite. |

## Letak fitur dan data

| Fitur | Tampilan | Pengolahan data |
| --- | --- | --- |
| Login, daftar, profil, password, hapus akun | [ui/akun](lib/ui/akun/) | [auth_service.dart](lib/service/auth_service.dart) |
| Riwayat pribadi, pencarian, detail, ubah, hapus | [ui/riwayat](lib/ui/riwayat/) | [riwayat_service.dart](lib/service/riwayat_service.dart) |
| Berita, filter kategori, tambah, edit, hapus oleh admin | [ui/berita](lib/ui/berita/) | [berita_service.dart](lib/service/berita_service.dart) |
| Komentar dan bintang, edit atau hapus oleh pemilik dan admin | [ui/tentang](lib/ui/tentang/) | [komentar_service.dart](lib/service/komentar_service.dart) |

[Skema database](lib/helpers/skema_database.dart) menggunakan lima tabel dalam `crackdetect.db` versi 4. Tabel `users` menyimpan akun, `session` mencatat siapa yang login, `inspections` menyimpan pemeriksaan, `comments` menyimpan masukan, dan `news` menyimpan artikel. Foto tersimpan sebagai file di perangkat.

Contoh alur CRUD riwayat yang bisa dijelaskan saat presentasi.

1. **Create** memanggil `simpanHasil()` lalu `tambah()` setelah deteksi berhasil.
2. **Read** memanggil `milikUser(user.id)` agar setiap akun melihat riwayatnya sendiri.
3. **Update** membuka `RiwayatForm`. Pengguna mengubah nama dan catatan. Foto, label, serta skor dipertahankan.
4. **Delete** meminta konfirmasi, menghapus baris di SQLite, lalu menghapus salinan foto yang disimpan aplikasi. Foto sumber di galeri tetap ada.

## Latihan dan pengujian

Coba pilih foto, simpan dengan nama **Dinding A**, cari di riwayat, lalu ubah nama menjadi **Dinding B**. Buka detail dan periksa apakah skor tetap sama. Hapus data latihan untuk memastikan jumlah riwayat di beranda ikut berubah.

```sh
flutter analyze
flutter test
```

Tes otomatis memakai server lokal atau respons simulasi untuk memeriksa alur Flutter. Untuk memeriksa kecocokan prediksi dengan Joblib, jalankan server asli dan bandingkan label serta skor dari foto masukan yang sama. Tes otomatis tidak mengukur akurasi model.
