import '../../domain/entities/chat_message.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/furniflow_repository.dart';
import '../../domain/services/ai_business_assistant_service.dart';
import 'local_rule_intent_ai_service.dart';

/// Clean service abstraction prepared for future secure external LLM integration.
///
/// Architectural Rules Enforced:
/// 1. NO external LLM API secrets or tokens embedded on the mobile client.
/// 2. Connects exclusively through an authenticated enterprise backend gateway.
/// 3. Transparently falls back to [LocalRuleIntentAiService] when offline or unconfigured.
class RemoteLlmAiService implements AiBusinessAssistantService {
  final String? backendGatewayUrl;
  final String? authToken;
  final LocalRuleIntentAiService _fallbackService;

  RemoteLlmAiService({
    this.backendGatewayUrl,
    this.authToken,
    LocalRuleIntentAiService? fallbackService,
  }) : _fallbackService = fallbackService ?? LocalRuleIntentAiService();

  @override
  List<String> getSuggestedQuestions(bool isArabic) {
    return _fallbackService.getSuggestedQuestions(isArabic);
  }

  @override
  Future<ChatMessage> processQuery({
    required String userQuery,
    required bool isArabic,
    required UserRole currentRole,
    required FurniFlowRepository repository,
  }) async {
    // If backend gateway is configured and reachable, forward request securely.
    // Otherwise, immediately delegate to local offline intent engine.
    if (backendGatewayUrl != null &&
        backendGatewayUrl!.isNotEmpty &&
        authToken != null) {
      try {
        // Future remote gateway call implementation here
        // (e.g. POST $backendGatewayUrl/api/v1/factory/assistant)
      } catch (_) {
        // Fallback on network failure
      }
    }

    return await _fallbackService.processQuery(
      userQuery: userQuery,
      isArabic: isArabic,
      currentRole: currentRole,
      repository: repository,
    );
  }
}
