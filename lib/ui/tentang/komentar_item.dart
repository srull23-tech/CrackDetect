import 'package:flutter/material.dart';

import '../../helpers/format_tanggal.dart';
import '../../model/comment_item.dart';
import '../../widget/komponen.dart';
import '../../widget/tema.dart';

class KomentarItem extends StatelessWidget {
  final CommentItem data;
  final bool bolehEdit;
  final VoidCallback onEdit;
  final VoidCallback onHapus;
  const KomentarItem({
    super.key,
    required this.data,
    required this.bolehEdit,
    required this.onEdit,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    final tanggal = formatTanggal(data.createdAt, denganJam: true);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Panel(
        children: [
          Row(
            children: [
              CircleAvatar(child: Text(data.initial)),
              const SizedBox(width: 12),
              Expanded(child: Text(data.username, style: judul)),
              if (bolehEdit)
                PopupMenuButton<String>(
                  onSelected: (aksi) {
                    if (aksi == 'edit') onEdit();
                    if (aksi == 'hapus') onHapus();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (int i = 1; i <= 5; i++)
                Icon(
                  i <= data.rating ? Icons.star : Icons.star_border,
                  color: Colors.amber.shade700,
                  size: 19,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(data.message),
          const SizedBox(height: 8),
          Text(
            data.isEdited ? '$tanggal • diedit' : tanggal,
            style: keterangan.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
