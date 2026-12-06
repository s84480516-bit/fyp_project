class UserEntity {
  final String id;
  final String name;
  final String email;
  final DateTime createdAt;
  final int totalScans;
  final int boycottsAvoided;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.totalScans = 0,
    this.boycottsAvoided = 0,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserEntity copyWith({
    String? id,
    String? name,
    String? email,
    DateTime? createdAt,
    int? totalScans,
    int? boycottsAvoided,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      totalScans: totalScans ?? this.totalScans,
      boycottsAvoided: boycottsAvoided ?? this.boycottsAvoided,
    );
  }
}
