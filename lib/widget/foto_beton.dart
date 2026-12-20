import 'dart:io';

import 'package:flutter/material.dart';

class FotoBeton extends StatelessWidget {
  final File foto;
  final double tinggi;
  final double? lebar;
  const FotoBeton(this.foto, {super.key, this.tinggi = 280, this.lebar});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: tinggi,
        width: lebar,
        child: Image.file(
          foto,
          fit: lebar == null ? BoxFit.contain : BoxFit.cover,
          errorBuilder: (context, error, stack) => const Center(
            child: Icon(Icons.broken_image_outlined, semanticLabel: 'Foto tidak tersedia'),
          ),
        ),
      ),
    );
  }
}
