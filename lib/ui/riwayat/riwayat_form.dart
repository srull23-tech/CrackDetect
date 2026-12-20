import 'package:flutter/material.dart';

import '../../model/inspection.dart';

class RiwayatForm extends StatefulWidget {
  final Inspection data;
  const RiwayatForm({super.key, required this.data});

  @override
  State<RiwayatForm> createState() => _RiwayatFormState();
}

class _RiwayatFormState extends State<RiwayatForm> {
  final _form = GlobalKey<FormState>();
  late String _nama;
  late String _catatan;

  @override
  void initState() {
    super.initState();
    _nama = widget.data.name;
    _catatan = widget.data.notes;
  }

  void _simpan() {
    if (!_form.currentState!.validate()) return;
    final lama = widget.data;
    final baru = Inspection(
      id: lama.id,
      userId: lama.userId,
      name: _nama.trim(),
      notes: _catatan.trim(),
      imagePath: lama.imagePath,
      date: lama.date,
      resultLabel: lama.resultLabel,
      confidence: lama.confidence,
    );
    Navigator.pop(context, baru);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Edit Pemeriksaan'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: _nama,
              onChanged: (isi) => _nama = isi,
              validator: (isi) =>
                  isi == null || isi.trim().isEmpty ? 'Nama wajib diisi.' : null,
              decoration: const InputDecoration(labelText: 'Nama Pemeriksaan'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              initialValue: _catatan,
              onChanged: (isi) => _catatan = isi,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Catatan Pemeriksaan'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        TextButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}
