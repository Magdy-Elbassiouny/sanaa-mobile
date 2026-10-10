import '../entities/chat_message.dart';
import '../entities/user_role.dart';
import '../repositories/furniflow_repository.dart';

abstract class AiBusinessAssistantService {
  /// Processes a conversational user query, retrieves relevant records
  /// from [repository] respecting [currentRole] permissions, and generates
  /// a factual [ChatMessage] response with supporting figures and actions.
  Future<ChatMessage> processQuery({
    required String userQuery,
    required bool isArabic,
    required UserRole currentRole,
    required FurniFlowRepository repository,
  });

  /// Predefined smart questions and quick suggestions for the user interface.
  List<String> getSuggestedQuestions(bool isArabic);
}
