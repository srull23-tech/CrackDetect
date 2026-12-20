import 'package:flutter/foundation.dart';

// Setiap angka naik, halaman yang mendengarkan akan membaca ulang data.
// Contoh: setelah menyimpan foto, Beranda dan Riwayat ikut diperbarui.
class AppEvents {
  AppEvents._();

  static final AppEvents instance = AppEvents._();

  final ValueNotifier<int> historyRevision = ValueNotifier<int>(0);
  final ValueNotifier<int> newsRevision = ValueNotifier<int>(0);
  final ValueNotifier<int> profileRevision = ValueNotifier<int>(0);

  void notifyHistoryChanged() {
    historyRevision.value++;
  }

  void notifyNewsChanged() {
    newsRevision.value++;
  }

  void notifyProfileChanged() {
    profileRevision.value++;
  }
}
