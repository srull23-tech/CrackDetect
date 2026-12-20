class AppUser {
  final int id;
  final String username;
  final String email;
  final String role;
  final String createdAt;
  final String? updatedAt;

  const AppUser({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isAdmin => role == 'admin';

  String get initial {
    final trimmed = username.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed[0].toUpperCase();
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as int,
      username: (map['username'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      role: (map['role'] as String?) ?? 'user',
      createdAt: (map['createdAt'] as String?) ?? '',
      updatedAt: map['updatedAt'] as String?,
    );
  }
}
