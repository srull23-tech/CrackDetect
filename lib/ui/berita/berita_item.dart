import 'package:flutter/material.dart';

import '../../helpers/news_icons.dart';
import '../../model/news.dart';
import '../../widget/tema.dart';

class GambarBerita extends StatelessWidget {
  final NewsArticle data;
  final double tinggi;
  const GambarBerita({super.key, required this.data, this.tinggi = 155});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      data.imageUrl,
      height: tinggi,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => Container(
        height: tinggi,
        color: const Color(0xFFE0EBFF),
        child: Icon(NewsIcons.resolve(data.iconKey), size: 48, color: biru),
      ),
    );
  }
}

class BeritaItem extends StatelessWidget {
  final NewsArticle data;
  final bool admin;
  final VoidCallback onBuka;
  final VoidCallback onEdit;
  final VoidCallback onHapus;
  const BeritaItem({
    super.key,
    required this.data,
    required this.admin,
    required this.onBuka,
    required this.onEdit,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onBuka,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GambarBerita(data: data),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.category.toUpperCase(),
                      style: const TextStyle(color: biru, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(data.title, style: judul),
                    const SizedBox(height: 6),
                    Text(data.description, style: keterangan),
                    Wrap(
                      spacing: 16,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(data.readTime, style: keterangan),
                        TextButton(
                          onPressed: onBuka,
                          child: const Text('Baca selengkapnya'),
                        ),
                      ],
                    ),
                    if (admin)
                      Wrap(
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
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red.shade800,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
