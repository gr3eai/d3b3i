class AIModel {
  final String id;
  final String name;
  final String provider;
  final String apiKey;
  final bool isActive;
  final ModelCapability capability;

  AIModel({
    required this.id,
    required this.name,
    required this.provider,
    required this.apiKey,
    this.isActive = true,
    this.capability = ModelCapability.general,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'provider': provider,
        'apiKey': apiKey,
        'isActive': isActive,
        'capability': capability.toString(),
      };

  factory AIModel.fromJson(Map<String, dynamic> json) => AIModel(
        id: json['id'],
        name: json['name'],
        provider: json['provider'],
        apiKey: json['apiKey'],
        isActive: json['isActive'] ?? true,
        capability: ModelCapability.values.firstWhere(
          (e) => e.toString() == json['capability'],
          orElse: () => ModelCapability.general,
        ),
      );
}

enum ModelCapability {
  general,
  code,
  chat,
  image,
  analysis,
}

class ChatMessage {
  final String id;
  final String content;
  final MessageRole role;
  final DateTime timestamp;
  final String? modelUsed;

  ChatMessage({
    required this.id,
    required this.content,
    required this.role,
    DateTime? timestamp,
    this.modelUsed,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'role': role.toString(),
        'timestamp': timestamp.toIso8601String(),
        'modelUsed': modelUsed,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'],
        content: json['content'],
        role: MessageRole.values.firstWhere(
          (e) => e.toString() == json['role'],
        ),
        timestamp: DateTime.parse(json['timestamp']),
        modelUsed: json['modelUsed'],
      );
}

enum MessageRole {
  user,
  assistant,
  system,
}
