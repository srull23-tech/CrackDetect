import 'package:flutter/material.dart';

import 'beranda.dart';
import 'berita/berita_page.dart';
import 'riwayat/riwayat_page.dart';
import 'tentang/tentang_page.dart';

class MenuUtama extends StatefulWidget {
  const MenuUtama({super.key});

  @override
  State<MenuUtama> createState() => _MenuUtamaState();
}

class _MenuUtamaState extends State<MenuUtama> {
  int _menu = 0;

  void _pindah(int nomor) {
    setState(() => _menu = nomor);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack menjaga isi pencarian saat pengguna berganti tab.
      body: IndexedStack(
        index: _menu,
        children: [
          Beranda(bukaBerita: () => _pindah(1)),
          const BeritaPage(),
          const RiwayatPage(),
          const TentangPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _menu,
        onDestinationSelected: _pindah,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.newspaper_outlined), label: 'News'),
          NavigationDestination(icon: Icon(Icons.history_rounded), label: 'Riwayat'),
          NavigationDestination(icon: Icon(Icons.info_outline_rounded), label: 'Tentang'),
        ],
      ),
    );
  }
}
