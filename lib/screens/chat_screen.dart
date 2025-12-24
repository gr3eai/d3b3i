import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../config/app_theme.dart';
import '../models/ai_model.dart';
import '../services/ai_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final AIService _aiService = AIService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String _selectedProvider = 'groq';
  final Map<String, String> _providerModels = {
    'groq': 'llama-3.3-70b-versatile',
    'openai': 'gpt-3.5-turbo',
    'together': 'meta-llama/Llama-3.3-70B-Instruct-Turbo-Free',
    'deepseek': 'deepseek-chat',
  };

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: _messageController.text,
      role: MessageRole.user,
    );

    setState(() {
      _messages.add(userMessage);
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      final response = await _aiService.sendMessage(
        message: userMessage.content,
        provider: _selectedProvider,
        model: _providerModels[_selectedProvider] ?? 'gpt-3.5-turbo',
        history: _messages.where((m) => m.role != MessageRole.system).toList(),
      );

      if (response['success'] == true) {
        final aiMessage = ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          content: response['content'],
          role: MessageRole.assistant,
          modelUsed: response['model'],
        );

        setState(() {
          _messages.add(aiMessage);
          _isLoading = false;
        });
      } else {
        final errorMessage = ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          content: response['error'] ?? 'حدث خطأ غير متوقع',
          role: MessageRole.assistant,
        );

        setState(() {
          _messages.add(errorMessage);
          _isLoading = false;
        });
      }
    } catch (e) {
      final errorMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: 'خطأ: $e',
        role: MessageRole.assistant,
      );

      setState(() {
        _messages.add(errorMessage);
        _isLoading = false;
      });
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => AppTheme.cyberGradient.createShader(bounds),
          child: const Text(
            'محادثة AI',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        backgroundColor: AppTheme.surfaceDark,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.dns, color: AppTheme.primaryCyan),
            onSelected: (value) {
              setState(() => _selectedProvider = value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'groq',
                child: Row(
                  children: [
                    Icon(Icons.flash_on, color: AppTheme.accentGreen),
                    SizedBox(width: 8),
                    Text('Groq (سريع)'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'openai',
                child: Row(
                  children: [
                    Icon(Icons.psychology, color: AppTheme.primaryCyan),
                    SizedBox(width: 8),
                    Text('OpenAI'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'together',
                child: Row(
                  children: [
                    Icon(Icons.group_work, color: AppTheme.secondaryPurple),
                    SizedBox(width: 8),
                    Text('Together AI'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'deepseek',
                child: Row(
                  children: [
                    Icon(Icons.search, color: AppTheme.accentGreen),
                    SizedBox(width: 8),
                    Text('DeepSeek'),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
            onPressed: () {
              setState(() => _messages.clear());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark,
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.primaryCyan.withValues(alpha: 0.3),
                ),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppTheme.primaryCyan, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'المزود الحالي: ${_getProviderName(_selectedProvider)}',
                    style: const TextStyle(
                      color: AppTheme.primaryCyan,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _messages.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      return FadeInUp(
                        delay: Duration(milliseconds: 50 * index),
                        child: _buildMessageBubble(_messages[index]),
                      );
                    },
                  ),
          ),
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircularProgressIndicator(
                    color: AppTheme.primaryCyan,
                    strokeWidth: 2,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'جاري التفكير...',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppTheme.cyberGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chat_bubble_outline,
              size: 60,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'ابدأ محادثة مع AI',
            style: TextStyle(
              color: AppTheme.primaryCyan,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'اسأل أي سؤال أو ابدأ محادثة',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.role == MessageRole.user;
    
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          gradient: isUser
              ? AppTheme.cyberGradient
              : LinearGradient(
                  colors: [
                    AppTheme.surfaceDark,
                    AppTheme.surfaceDark.withValues(alpha: 0.7),
                  ],
                ),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(16),
          ),
          border: Border.all(
            color: isUser
                ? AppTheme.primaryCyan.withValues(alpha: 0.5)
                : AppTheme.accentGreen.withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: (isUser ? AppTheme.primaryCyan : AppTheme.accentGreen)
                  .withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isUser ? Icons.person : Icons.smart_toy,
                  size: 16,
                  color: isUser ? Colors.white : AppTheme.accentGreen,
                ),
                const SizedBox(width: 6),
                Text(
                  isUser ? 'أنت' : 'AI',
                  style: TextStyle(
                    color: isUser ? Colors.white : AppTheme.accentGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              message.content,
              style: TextStyle(
                color: isUser ? Colors.white : Colors.white.withValues(alpha: 0.9),
                fontSize: 15,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _formatTime(message.timestamp),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        border: Border(
          top: BorderSide(
            color: AppTheme.primaryCyan.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                style: const TextStyle(color: Colors.white),
                maxLines: null,
                decoration: InputDecoration(
                  hintText: 'اكتب رسالتك...',
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(
                      color: AppTheme.primaryCyan.withValues(alpha: 0.3),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(
                      color: AppTheme.primaryCyan.withValues(alpha: 0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(
                      color: AppTheme.primaryCyan,
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                gradient: AppTheme.cyberGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryCyan.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white),
                onPressed: _isLoading ? null : _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _getProviderName(String provider) {
    switch (provider) {
      case 'groq':
        return 'Groq (سريع جداً)';
      case 'openai':
        return 'OpenAI GPT';
      case 'together':
        return 'Together AI';
      case 'deepseek':
        return 'DeepSeek';
      default:
        return provider;
    }
  }
}
