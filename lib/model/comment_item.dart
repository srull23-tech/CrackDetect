class CommentItem {
  final int id;
  final int? userId;
  final String username;
  final int rating;
  final String message;
  final String createdAt;
  final String? updatedAt;

  const CommentItem({
    required this.id,
    this.userId,
    required this.username,
    required this.rating,
    required this.message,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isEdited => updatedAt != null && updatedAt!.isNotEmpty;

  String get initial {
    final trimmed = username.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed[0].toUpperCase();
  }

  factory CommentItem.fromMap(Map<String, dynamic> map) {
    return CommentItem(
      id: map['id'] as int,
      userId: map['userId'] as int?,
      username: (map['username'] as String?) ?? 'Pengguna',
      rating: (map['rating'] as num?)?.toInt() ?? 0,
      message: (map['message'] as String?) ?? '',
      createdAt: (map['createdAt'] as String?) ?? '',
      updatedAt: map['updatedAt'] as String?,
    );
  }
}
