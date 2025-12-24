import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ai_model.dart';
import '../models/agent_tool.dart';

class AIService {
  static const String togetherApiKey = '1bce60114d699d9ab9cefe3fa0e6799d468c9653ed1859617672e2c686c7706b';
  static const String groqApiKey = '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';
  static const String deepSeekApiKey = 'sk-2853a7d7aca74ccca6626c5c2130f9dd';
  static const String openAiApiKey = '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';
  
  static const String togetherBaseUrl = 'https://api.together.xyz/v1';
  static const String groqBaseUrl = 'https://api.groq.com/openai/v1';
  static const String deepSeekBaseUrl = 'https://api.deepseek.com/v1';
  static const String openAiBaseUrl = 'https://api.openai.com/v1';

  Future<Map<String, dynamic>> sendMessage({
    required String message,
    required String provider,
    String model = 'gpt-3.5-turbo',
    List<ChatMessage>? history,
  }) async {
    try {
      final baseUrl = _getBaseUrl(provider);
      final apiKey = _getApiKey(provider);
      
      final messages = [
        if (history != null)
          ...history.map((msg) => {
            'role': msg.role.toString().split('.').last,
            'content': msg.content,
          }),
        {'role': 'user', 'content': message},
      ];

      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': model,
          'messages': messages,
          'temperature': 0.7,
          'max_tokens': 2000,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'content': data['choices'][0]['message']['content'],
          'model': model,
          'provider': provider,
        };
      } else {
        return {
          'success': false,
          'error': 'خطأ في الاتصال: ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'خطأ: $e',
      };
    }
  }

  Future<List<AgentTool>> getAvailableTools() async {
    return [
      AgentTool(
        id: '1',
        name: 'Agent Tool',
        description: 'إطلاق وكيل جديد للبحث والتحليل المتقدم',
        icon: '🤖',
        type: ToolType.agent,
      ),
      AgentTool(
        id: '2',
        name: 'Edit Tool',
        description: 'تحرير الملفات والكود بدقة عالية',
        icon: '✏️',
        type: ToolType.edit,
      ),
      AgentTool(
        id: '3',
        name: 'Memory Tool',
        description: 'إدارة الذاكرة والمعلومات المحفوظة',
        icon: '🧠',
        type: ToolType.memory,
      ),
      AgentTool(
        id: '4',
        name: 'Batch Execution',
        description: 'تنفيذ مهام متعددة بشكل دفعي',
        icon: '⚡',
        type: ToolType.batch,
      ),
      AgentTool(
        id: '5',
        name: 'Search Tool',
        description: 'البحث في الملفات والمشاريع',
        icon: '🔍',
        type: ToolType.search,
      ),
      AgentTool(
        id: '6',
        name: 'Clear Tool',
        description: 'تنظيف وإدارة البيانات',
        icon: '🧹',
        type: ToolType.clear,
      ),
    ];
  }

  String _getBaseUrl(String provider) {
    switch (provider.toLowerCase()) {
      case 'together':
        return togetherBaseUrl;
      case 'groq':
        return groqBaseUrl;
      case 'deepseek':
        return deepSeekBaseUrl;
      case 'openai':
      default:
        return openAiBaseUrl;
    }
  }

  String _getApiKey(String provider) {
    switch (provider.toLowerCase()) {
      case 'together':
        return togetherApiKey;
      case 'groq':
        return groqApiKey;
      case 'deepseek':
        return deepSeekApiKey;
      case 'openai':
      default:
        return openAiApiKey;
    }
  }
}
