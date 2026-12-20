import 'package:flutter/material.dart';

class NewsIcons {
  NewsIcons._();

  static const Map<String, IconData> options = {
    'foundation': Icons.foundation_rounded,
    'repair': Icons.home_repair_service_rounded,
    'tips': Icons.tips_and_updates_rounded,
    'check': Icons.fact_check_rounded,
    'search': Icons.search_rounded,
    'article': Icons.article_rounded,
    'construction': Icons.construction_rounded,
    'engineering': Icons.engineering_rounded,
    'warning': Icons.warning_amber_rounded,
  };

  static const Map<String, String> labels = {
    'foundation': 'Fondasi',
    'repair': 'Perbaikan',
    'tips': 'Tips',
    'check': 'Pemeriksaan',
    'search': 'Analisis',
    'article': 'Artikel',
    'construction': 'Konstruksi',
    'engineering': 'Teknik',
    'warning': 'Peringatan',
  };

  static IconData resolve(String key) {
    return options[key] ?? Icons.article_rounded;
  }

  static String labelFor(String key) {
    return labels[key] ?? 'Artikel';
  }
}
