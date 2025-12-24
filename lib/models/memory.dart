class Memory {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> tags;
  final MemoryType type;

  Memory({
    required this.id,
    required this.title,
    required this.content,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.tags = const [],
    this.type = MemoryType.general,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'tags': tags,
        'type': type.toString(),
      };

  factory Memory.fromJson(Map<String, dynamic> json) => Memory(
        id: json['id'],
        title: json['title'],
        content: json['content'],
        createdAt: DateTime.parse(json['createdAt']),
        updatedAt: DateTime.parse(json['updatedAt']),
        tags: List<String>.from(json['tags'] ?? []),
        type: MemoryType.values.firstWhere(
          (e) => e.toString() == json['type'],
          orElse: () => MemoryType.general,
        ),
      );

  Memory copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    MemoryType? type,
  }) {
    return Memory(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
      type: type ?? this.type,
    );
  }
}

enum MemoryType {
  general,
  user,
  local,
  project,
}

extension MemoryTypeExtension on MemoryType {
  String get displayName {
    switch (this) {
      case MemoryType.general:
        return 'عام';
      case MemoryType.user:
        return 'مستخدم';
      case MemoryType.local:
        return 'محلي';
      case MemoryType.project:
        return 'مشروع';
    }
  }
}
