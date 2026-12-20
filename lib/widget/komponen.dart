import 'package:flutter/material.dart';

import 'tema.dart';

void tampilPesan(BuildContext context, String pesan) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(pesan)));
}

Future<bool> konfirmasi(
  BuildContext context,
  String judul,
  String pesan, {
  String aksi = 'Hapus',
}) async {
  final setuju = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(judul),
      content: Text(pesan),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(aksi, style: const TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
  return setuju == true;
}

// Panel putih yang dipakai di beberapa halaman.
class Panel extends StatelessWidget {
  final List<Widget> children;
  const Panel({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      ),
    );
  }
}

class KolomPencarian extends StatefulWidget {
  final String petunjuk;
  final ValueChanged<String> onChanged;
  const KolomPencarian({super.key, required this.petunjuk, required this.onChanged});

  @override
  State<KolomPencarian> createState() => _KolomPencarianState();
}

class _KolomPencarianState extends State<KolomPencarian> {
  final _kata = TextEditingController();
  @override
  void dispose() {
    _kata.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _kata,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        hintText: widget.petunjuk,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _kata.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Hapus pencarian',
                icon: const Icon(Icons.close),
                onPressed: () {
                  _kata.clear();
                  widget.onChanged('');
                },
              ),
      ),
    );
  }
}

class PesanKosong extends StatelessWidget {
  final String teks;
  final VoidCallback? ulang;
  const PesanKosong(this.teks, {super.key, this.ulang});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(26),
      child: Column(
        children: [
          Icon(
            ulang == null ? Icons.inbox_outlined : Icons.error_outline,
            color: biru,
            size: 42,
          ),
          const SizedBox(height: 12),
          Text(teks, textAlign: TextAlign.center, style: keterangan),
          if (ulang != null) TextButton(onPressed: ulang, child: const Text('Coba Lagi')),
        ],
      ),
    );
  }
}
