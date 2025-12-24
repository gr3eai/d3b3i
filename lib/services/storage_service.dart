import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/memory.dart';
import '../models/agent_tool.dart';

class StorageService {
  static const String memoryBoxName = 'memories';
  static const String toolsBoxName = 'agent_tools';
  static const String settingsBoxName = 'settings';

  static Box<dynamic>? _memoryBox;
  static Box<dynamic>? _toolsBox;
  static Box<dynamic>? _settingsBox;

  static Future<void> init() async {
    await Hive.initFlutter();
    
    _memoryBox = await Hive.openBox(memoryBoxName);
    _toolsBox = await Hive.openBox(toolsBoxName);
    _settingsBox = await Hive.openBox(settingsBoxName);
  }

  // Memory Operations
  static Future<void> saveMemory(Memory memory) async {
    await _memoryBox?.put(memory.id, jsonEncode(memory.toJson()));
  }

  static Future<List<Memory>> getAllMemories() async {
    final keys = _memoryBox?.keys ?? [];
    final memories = <Memory>[];
    
    for (var key in keys) {
      final value = _memoryBox?.get(key);
      if (value != null) {
        try {
          memories.add(Memory.fromJson(jsonDecode(value)));
        } catch (e) {
          continue;
        }
      }
    }
    
    memories.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return memories;
  }

  static Future<Memory?> getMemory(String id) async {
    final value = _memoryBox?.get(id);
    if (value != null) {
      try {
        return Memory.fromJson(jsonDecode(value));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  static Future<void> deleteMemory(String id) async {
    await _memoryBox?.delete(id);
  }

  static Future<List<Memory>> searchMemories(String query) async {
    final allMemories = await getAllMemories();
    return allMemories.where((memory) {
      return memory.title.toLowerCase().contains(query.toLowerCase()) ||
             memory.content.toLowerCase().contains(query.toLowerCase()) ||
             memory.tags.any((tag) => tag.toLowerCase().contains(query.toLowerCase()));
    }).toList();
  }

  // Tools Operations
  static Future<void> saveTool(AgentTool tool) async {
    await _toolsBox?.put(tool.id, jsonEncode(tool.toJson()));
  }

  static Future<List<AgentTool>> getAllTools() async {
    final keys = _toolsBox?.keys ?? [];
    final tools = <AgentTool>[];
    
    for (var key in keys) {
      final value = _toolsBox?.get(key);
      if (value != null) {
        try {
          tools.add(AgentTool.fromJson(jsonDecode(value)));
        } catch (e) {
          continue;
        }
      }
    }
    
    return tools;
  }

  static Future<void> updateToolStatus(String id, bool isActive) async {
    final tool = await getTool(id);
    if (tool != null) {
      await saveTool(tool.copyWith(isActive: isActive, lastUsed: DateTime.now()));
    }
  }

  static Future<AgentTool?> getTool(String id) async {
    final value = _toolsBox?.get(id);
    if (value != null) {
      try {
        return AgentTool.fromJson(jsonDecode(value));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  // Settings Operations
  static Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox?.put(key, value);
  }

  static dynamic getSetting(String key, {dynamic defaultValue}) {
    return _settingsBox?.get(key, defaultValue: defaultValue);
  }

  static Future<void> deleteSetting(String key) async {
    await _settingsBox?.delete(key);
  }

  // Theme
  static Future<void> saveThemeMode(bool isDark) async {
    await saveSetting('isDarkMode', isDark);
  }

  static bool getThemeMode() {
    return getSetting('isDarkMode', defaultValue: true);
  }

  // Clear all data
  static Future<void> clearAllData() async {
    await _memoryBox?.clear();
    await _toolsBox?.clear();
    await _settingsBox?.clear();
  }
}
