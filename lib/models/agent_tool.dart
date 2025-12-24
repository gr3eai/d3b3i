class AgentTool {
  final String id;
  final String name;
  final String description;
  final String icon;
  final ToolType type;
  final bool isActive;
  final DateTime lastUsed;

  AgentTool({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.type,
    this.isActive = false,
    DateTime? lastUsed,
  }) : lastUsed = lastUsed ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'icon': icon,
        'type': type.toString(),
        'isActive': isActive,
        'lastUsed': lastUsed.toIso8601String(),
      };

  factory AgentTool.fromJson(Map<String, dynamic> json) => AgentTool(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        icon: json['icon'],
        type: ToolType.values.firstWhere(
          (e) => e.toString() == json['type'],
          orElse: () => ToolType.general,
        ),
        isActive: json['isActive'] ?? false,
        lastUsed: DateTime.parse(json['lastUsed']),
      );

  AgentTool copyWith({
    String? id,
    String? name,
    String? description,
    String? icon,
    ToolType? type,
    bool? isActive,
    DateTime? lastUsed,
  }) {
    return AgentTool(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      lastUsed: lastUsed ?? this.lastUsed,
    );
  }
}

enum ToolType {
  agent,
  edit,
  memory,
  batch,
  search,
  clear,
  general,
}

extension ToolTypeExtension on ToolType {
  String get displayName {
    switch (this) {
      case ToolType.agent:
        return 'أداة الوكيل';
      case ToolType.edit:
        return 'أداة التحرير';
      case ToolType.memory:
        return 'أداة الذاكرة';
      case ToolType.batch:
        return 'التنفيذ الدفعي';
      case ToolType.search:
        return 'أداة البحث';
      case ToolType.clear:
        return 'أداة التنظيف';
      case ToolType.general:
        return 'أداة عامة';
    }
  }
}
