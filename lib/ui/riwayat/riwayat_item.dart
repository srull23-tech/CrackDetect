import 'dart:io';

import 'package:flutter/material.dart';

import '../../helpers/format_tanggal.dart';
import '../../model/hasil_deteksi.dart';
import '../../model/inspection.dart';
import '../../widget/foto_beton.dart';
import '../../widget/tema.dart';

class RiwayatItem extends StatelessWidget {
  final Inspection data;
  final VoidCallback onEdit;
  final VoidCallback onHapus;
  const RiwayatItem({
    super.key,
    required this.data,
    required this.onEdit,
    required this.onHapus,
  });

  void _detail(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(data.name),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FotoBeton(File(data.imagePath), tinggi: 200),
            const SizedBox(height: 14),
            Text('Tanggal pemeriksaan: ${formatTanggal(data.date)}'),
            Text("Hasil deteksi: ${data.resultLabel ?? 'Belum dianalisis'}"),
            if (data.confidence != null)
              Text('Skor model: ${formatSkor(data.confidence!)}'),
            const SizedBox(height: 14),
            const Text('Catatan', style: judul),
            Text(data.notes.isEmpty ? 'Tidak ada catatan.' : data.notes),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _detail(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    FotoBeton(File(data.imagePath), tinggi: 76, lebar: 76),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data.name,
                            style: judul,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(formatTanggal(data.date), style: keterangan),
                          Text(
                            data.resultLabel ?? 'Belum dianalisis',
                            style: const TextStyle(color: biru),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (data.notes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      data.notes,
                      style: keterangan,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                Wrap(
                  alignment: WrapAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                    TextButton.icon(
                      onPressed: onHapus,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Hapus'),
                      style: TextButton.styleFrom(foregroundColor: Colors.red.shade800),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
