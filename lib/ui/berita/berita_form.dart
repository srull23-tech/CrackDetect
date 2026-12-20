import 'package:flutter/material.dart';

import '../../helpers/news_icons.dart';
import '../../model/news.dart';
import '../../service/app_events.dart';
import '../../service/auth_service.dart';
import '../../service/berita_service.dart';
import '../../widget/komponen.dart';
import '../../widget/tema.dart';

Future<NewsArticle?> bukaFormBerita(BuildContext context, [NewsArticle? data]) {
  return Navigator.push<NewsArticle>(
    context,
    MaterialPageRoute(builder: (_) => BeritaForm(data: data)),
  );
}

// Satu pasang controller untuk setiap bagian artikel yang bisa ditambah atau dihapus.
class _Bagian {
  final judul = TextEditingController();
  final isi = TextEditingController();

  void dispose() {
    judul.dispose();
    isi.dispose();
  }
}

class BeritaForm extends StatefulWidget {
  final NewsArticle? data;
  const BeritaForm({super.key, this.data});

  @override
  State<BeritaForm> createState() => _BeritaFormState();
}

class _BeritaFormState extends State<BeritaForm> {
  final _form = GlobalKey<FormState>();
  final _judul = TextEditingController();
  final _kategori = TextEditingController();
  final _deskripsi = TextEditingController();
  final _waktu = TextEditingController(text: '5 menit');
  final _gambar = TextEditingController();
  final _bagian = <_Bagian>[];
  String _ikon = 'article';
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final lama = widget.data;
    if (lama != null) {
      _judul.text = lama.title;
      _kategori.text = lama.category;
      _deskripsi.text = lama.description;
      _waktu.text = lama.readTime;
      _gambar.text = lama.imageUrl;
      if (NewsIcons.options.containsKey(lama.iconKey)) _ikon = lama.iconKey;
      for (final isi in lama.sections) {
        final bagian = _Bagian();
        bagian.judul.text = isi.title;
        bagian.isi.text = isi.body;
        _bagian.add(bagian);
      }
    }
    if (_bagian.isEmpty) _bagian.add(_Bagian());
  }

  @override
  void dispose() {
    _judul.dispose();
    _kategori.dispose();
    _deskripsi.dispose();
    _gambar.dispose();
    _waktu.dispose();
    for (final bagian in _bagian) {
      bagian.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_menyimpan || !_form.currentState!.validate()) return;
    final user = AuthService.instance.currentUser;
    if (user == null || !user.isAdmin) {
      tampilPesan(context, 'Hanya admin yang dapat mengelola berita.');
      return;
    }

    final isi = <ArticleSection>[];
    for (final bagian in _bagian) {
      isi.add(
        ArticleSection(title: bagian.judul.text.trim(), body: bagian.isi.text.trim()),
      );
    }
    final lama = widget.data;
    final sekarang = DateTime.now().toIso8601String();
    final artikel = NewsArticle(
      id: lama?.id,
      title: _judul.text.trim(),
      category: _kategori.text.trim(),
      description: _deskripsi.text.trim(),
      readTime: _waktu.text.trim(),
      imageUrl: _gambar.text.trim(),
      iconKey: _ikon,
      sections: isi,
      authorId: lama?.authorId ?? user.id,
      authorName: lama?.authorName ?? user.username,
      createdAt: lama?.createdAt ?? sekarang,
      updatedAt: lama == null ? null : sekarang,
    );

    setState(() => _menyimpan = true);
    try {
      if (lama == null) {
        await BeritaService.tambah(artikel);
      } else {
        await BeritaService.ubah(artikel);
      }
      AppEvents.instance.notifyNewsChanged();
      if (!mounted) return;
      tampilPesan(
        context,
        lama == null ? 'Berita berhasil ditambahkan.' : 'Berita berhasil diperbarui.',
      );
      Navigator.pop(context, artikel);
    } catch (_) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      tampilPesan(context, 'Gagal menyimpan berita.');
    }
  }

  Widget _kolom(String label, TextEditingController controller, {int baris = 1}) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: TextFormField(
        controller: controller,
        maxLines: baris,
        decoration: InputDecoration(labelText: label, alignLabelWithHint: true),
        validator: (nilai) {
          final isi = nilai?.trim() ?? '';
          if (isi.isEmpty) return '$label wajib diisi.';
          if (controller == _judul && isi.length < 3) return 'Judul minimal 3 karakter.';
          if (controller == _gambar) {
            final url = Uri.tryParse(isi);
            if (url == null ||
                url.host.isEmpty ||
                !['http', 'https'].contains(url.scheme)) {
              return 'Isi alamat gambar dengan awalan http:// atau https://';
            }
          }
          return null;
        },
      ),
    );
  }

  Widget _formBagian(int index) {
    final bagian = _bagian[index];
    return Padding(
      key: ObjectKey(bagian),
      padding: const EdgeInsets.only(bottom: 14),
      child: Panel(
        children: [
          Row(
            children: [
              Expanded(child: Text('Bagian ${index + 1}', style: judul)),
              if (_bagian.length > 1)
                IconButton(
                  tooltip: 'Hapus bagian',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    setState(() => _bagian.removeAt(index));
                    bagian.dispose();
                  },
                ),
            ],
          ),
          _kolom('Judul Bagian', bagian.judul),
          _kolom('Isi Bagian', bagian.isi, baris: 5),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.data != null;
    return Scaffold(
      appBar: AppBar(title: Text(edit ? 'Edit Berita' : 'Tambah Berita')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Panel(
                  children: [
                    const Text('Informasi Berita', style: judul),
                    _kolom('Judul Berita', _judul),
                    _kolom('Kategori', _kategori),
                    _kolom('Deskripsi Singkat', _deskripsi, baris: 3),
                    _kolom('Waktu Baca', _waktu),
                    _kolom('URL Gambar', _gambar),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _ikon,
                      decoration: const InputDecoration(labelText: 'Ikon Berita'),
                      items: [
                        for (final key in NewsIcons.options.keys)
                          DropdownMenuItem(
                            value: key,
                            child: Row(
                              children: [
                                Icon(NewsIcons.resolve(key)),
                                const SizedBox(width: 8),
                                Text(NewsIcons.labelFor(key)),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (nilai) {
                        if (nilai != null) _ikon = nilai;
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                for (int i = 0; i < _bagian.length; i++) _formBagian(i),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _bagian.add(_Bagian())),
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Bagian'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _menyimpan ? null : _simpan,
                  child: Text(edit ? 'Simpan Perubahan' : 'Simpan Berita'),
                ),
                TextButton(
                  onPressed: _menyimpan ? null : () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
