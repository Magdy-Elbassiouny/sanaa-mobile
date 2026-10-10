import 'package:flutter/material.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/furniflow_repository.dart';
import '../../domain/services/ai_business_assistant_service.dart';

class AiChatProvider extends ChangeNotifier {
  final FurniFlowRepository repository;
  final AiBusinessAssistantService aiService;

  UserRole _currentRole = UserRole.factoryManager;
  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _isThinking = false;
  String? _errorMessage;

  AiChatProvider({
    required this.repository,
    required this.aiService,
  });

  UserRole get currentRole => _currentRole;
  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isThinking => _isThinking;
  String? get errorMessage => _errorMessage;

  void setRole(UserRole role) {
    if (_currentRole != role) {
      _currentRole = role;
      notifyListeners();
    }
  }

  List<String> getSuggestedQuestions(bool isArabic) {
    return aiService.getSuggestedQuestions(isArabic);
  }

  Future<void> loadChatHistory(bool isArabic) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _messages = await repository.getChatHistory();
      if (_messages.isEmpty) {
        // Seed initial friendly welcome message
        final welcomeMsg = ChatMessage(
          id: IdGenerator.nextUuid(),
          text: isArabic
              ? 'مرحباً بك! أنا مساعد فورنيفلو الذكي لإدارة مصانع وورش الأثاث (دمياط والمنصورة).\n'
                'يمكنك سؤالي مباشرة عن حركة الإنتاج، الخامات، المبيعات، ومراقبة التكاليف.'
              : 'Welcome! I am your FurniFlow AI Operations Assistant.\n'
                'Ask me about active production orders, timber inventory, cost variances, or bottlenecks.',
          isUser: false,
          timestamp: DateTime.now(),
        );
        _messages = [welcomeMsg];
        await repository.saveChatMessage(welcomeMsg);
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> sendUserMessage(String query, bool isArabic) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty || _isThinking) return;

    final userMessage = ChatMessage(
      id: IdGenerator.nextUuid(),
      text: trimmed,
      isUser: true,
      timestamp: DateTime.now(),
    );

    _messages.add(userMessage);
    _isThinking = true;
    notifyListeners();

    try {
      await repository.saveChatMessage(userMessage);

      // Process query through AI Service
      final assistantResponse = await aiService.processQuery(
        userQuery: trimmed,
        isArabic: isArabic,
        currentRole: _currentRole,
        repository: repository,
      );

      _messages.add(assistantResponse);
      await repository.saveChatMessage(assistantResponse);

      _isThinking = false;
      notifyListeners();
    } catch (e) {
      _isThinking = false;
      _errorMessage = e.toString();
      final errMessage = ChatMessage(
        id: IdGenerator.nextUuid(),
        text: isArabic
            ? 'حدث خطأ أثناء معالجة الاستعلام: $e'
            : 'An error occurred while processing query: $e',
        isUser: false,
        timestamp: DateTime.now(),
      );
      _messages.add(errMessage);
      notifyListeners();
    }
  }

  Future<void> clearHistory(bool isArabic) async {
    _isLoading = true;
    notifyListeners();

    try {
      await repository.clearChatHistory();
      _messages = [];
      await loadChatHistory(isArabic);
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
