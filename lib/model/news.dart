import 'dart:convert';

class ArticleSection {
  final String title;
  final String body;

  const ArticleSection({required this.title, required this.body});

  Map<String, dynamic> toMap() {
    return {'title': title, 'body': body};
  }

  factory ArticleSection.fromMap(Map<String, dynamic> map) {
    return ArticleSection(
      title: (map['title'] as String?) ?? '',
      body: (map['body'] as String?) ?? '',
    );
  }
}

class NewsArticle {
  final int? id;
  final String title;
  final String category;
  final String description;
  final String imageUrl;
  final String iconKey;
  final String readTime;
  final List<ArticleSection> sections;
  final int? authorId;
  final String? authorName;
  final String? createdAt;
  final String? updatedAt;

  const NewsArticle({
    this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.iconKey,
    required this.readTime,
    required this.sections,
    this.authorId,
    this.authorName,
    this.createdAt,
    this.updatedAt,
  });

  factory NewsArticle.fromMap(Map<String, dynamic> map) {
    // SQLite menyimpan bagian artikel sebagai teks JSON.
    final sections = <ArticleSection>[];
    dynamic isi = map['sections'];
    if (isi is String && isi.isNotEmpty) {
      try {
        isi = jsonDecode(isi);
      } on FormatException {
        isi = [];
      }
    }
    if (isi is List) {
      for (final bagian in isi) {
        if (bagian is Map<String, dynamic>) {
          sections.add(ArticleSection.fromMap(bagian));
        }
      }
    }

    return NewsArticle(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      category: (map['category'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      imageUrl: (map['imageUrl'] as String?) ?? '',
      iconKey: (map['iconKey'] as String?) ?? 'article',
      readTime: (map['readTime'] as String?) ?? '5 menit',
      sections: sections,
      authorId: map['authorId'] as int?,
      authorName: map['authorName'] as String?,
      createdAt: map['createdAt'] as String?,
      updatedAt: map['updatedAt'] as String?,
    );
  }

  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = <String, dynamic>{
      'title': title,
      'category': category,
      'description': description,
      'imageUrl': imageUrl,
      'iconKey': iconKey,
      'readTime': readTime,
      'sections': jsonEncode(sections.map((section) => section.toMap()).toList()),
      'authorId': authorId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };

    if (includeId && id != null) {
      map['id'] = id;
    }

    return map;
  }
}
