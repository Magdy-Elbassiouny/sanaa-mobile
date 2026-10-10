import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../domain/entities/chat_message.dart';
import '../../../domain/entities/user_role.dart';
import '../../providers/ai_chat_provider.dart';
import '../../widgets/furniflow_app_bar.dart';
import '../costing/cost_analysis_screen.dart';
import '../inventory/inventory_screen.dart';
import '../manufacturing/manufacturing_orders_screen.dart';
import '../orders/orders_list_screen.dart';
import '../quality/quality_checks_screen.dart';

class AiChatAssistantScreen extends StatefulWidget {
  const AiChatAssistantScreen({super.key});

  @override
  State<AiChatAssistantScreen> createState() => _AiChatAssistantScreenState();
}

class _AiChatAssistantScreenState extends State<AiChatAssistantScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isArabic = context.read<LocaleProvider>().isArabic;
      context.read<AiChatProvider>().loadChatHistory(isArabic);
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
    final chatProvider = context.watch<AiChatProvider>();
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final isArabic = context.watch<LocaleProvider>().isArabic;

    final suggestions = chatProvider.getSuggestedQuestions(isArabic);

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: FurniFlowAppBar(
        title: isArabic ? 'مساعد الأعمال الذكي' : 'AI Business Assistant',
        showBackButton: true,
        actions: [
          // Clear Chat History Button
          IconButton(
            tooltip: isArabic ? 'مسح المحادثة' : 'Clear Chat',
            icon: const Icon(Icons.delete_sweep_rounded),
            onPressed: () => _confirmClearHistory(context, isArabic),
          ),
        ],
      ),
      body: Column(
        children: [
          // Role & Engine Banner
          _buildRoleAndEngineBar(
            context,
            currentRole: chatProvider.currentRole,
            isDark: isDark,
            isArabic: isArabic,
          ),

          // Messages List
          Expanded(
            child: chatProvider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.woodPrimary,
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    itemCount:
                        chatProvider.messages.length +
                        (chatProvider.isThinking ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == chatProvider.messages.length &&
                          chatProvider.isThinking) {
                        return _buildThinkingBubble(
                          isDark: isDark,
                          isArabic: isArabic,
                        );
                      }
                      final msg = chatProvider.messages[index];
                      return _buildMessageItem(
                        context,
                        message: msg,
                        isDark: isDark,
                        isArabic: isArabic,
                      );
                    },
                  ),
          ),

          // Smart Suggestions Chips
          _buildSuggestionsRow(
            suggestions: suggestions,
            isDark: isDark,
            onSelect: (q) {
              chatProvider.sendUserMessage(q, isArabic);
              _scrollToBottom();
            },
          ),

          // Input Field Bar
          _buildInputBar(
            context,
            isDark: isDark,
            isArabic: isArabic,
            onSend: (text) {
              chatProvider.sendUserMessage(text, isArabic);
              _inputController.clear();
              _scrollToBottom();
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Top Role & Engine Bar
  // ---------------------------------------------------------------------------
  Widget _buildRoleAndEngineBar(
    BuildContext context, {
    required UserRole currentRole,
    required bool isDark,
    required bool isArabic,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isDark ? AppColors.woodPillDark : AppColors.woodPillLight,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              Icons.shield_outlined,
              size: 16,
              color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'صلاحية الدور الحالي:' : 'Active Demo Role:',
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                Text(
                  currentRole.localized(isArabic),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<UserRole>(
            tooltip: isArabic ? 'تغيير الدور' : 'Switch Role',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Text(
                    isArabic ? 'تبديل' : 'Switch',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.woodLight
                          : AppColors.woodPrimary,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.arrow_drop_down,
                    size: 16,
                    color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                  ),
                ],
              ),
            ),
            onSelected: (role) {
              context.read<AiChatProvider>().setRole(role);
            },
            itemBuilder: (ctx) => UserRole.values.map((r) {
              return PopupMenuItem(
                value: r,
                child: Text(r.localized(isArabic)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Message Item
  // ---------------------------------------------------------------------------
  Widget _buildMessageItem(
    BuildContext context, {
    required ChatMessage message,
    required bool isDark,
    required bool isArabic,
  }) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.woodPillDark
                    : AppColors.woodPillLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.weekend_rounded,
                size: 16,
                color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser
                    ? (isDark ? AppColors.woodLight : AppColors.woodPrimary)
                    : (isDark ? AppColors.darkSurface : Colors.white),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(AppDimensions.radiusMd),
                  topRight: const Radius.circular(AppDimensions.radiusMd),
                  bottomLeft: Radius.circular(
                    isUser ? AppDimensions.radiusMd : 2,
                  ),
                  bottomRight: Radius.circular(
                    isUser ? 2 : AppDimensions.radiusMd,
                  ),
                ),
                border: isUser
                    ? null
                    : Border.all(
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: isUser
                          ? (isDark ? AppColors.darkBackground : Colors.white)
                          : (isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary),
                    ),
                  ),

                  // Stat highlights badges (if present)
                  if (message.metadata?.statHighlights != null &&
                      message.metadata!.statHighlights!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: message.metadata!.statHighlights!.entries.map((
                        entry,
                      ) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkBackground
                                : AppColors.lightBackground,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "${entry.key}: ",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary,
                                ),
                              ),
                              Text(
                                entry.value,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.woodLight
                                      : AppColors.woodPrimary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],

                  // Action Link Button
                  if (message.metadata?.actionType != null &&
                      message.metadata!.actionType != ChatActionType.none &&
                      message.metadata!.localizedActionLabel(isArabic) !=
                          null) ...[
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        side: BorderSide(
                          color: isDark
                              ? AppColors.woodLight
                              : AppColors.woodPrimary,
                        ),
                      ),
                      icon: Icon(
                        Icons.launch_rounded,
                        size: 14,
                        color: isDark
                            ? AppColors.woodLight
                            : AppColors.woodPrimary,
                      ),
                      label: Text(
                        message.metadata!.localizedActionLabel(isArabic)!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.woodLight
                              : AppColors.woodPrimary,
                        ),
                      ),
                      onPressed: () => _handleActionNavigation(
                        context,
                        message.metadata!.actionType,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.woodLight.withAlpha(50)
                    : AppColors.woodPrimary.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_rounded,
                size: 16,
                color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildThinkingBubble({required bool isDark, required bool isArabic}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: isDark ? AppColors.woodPillDark : AppColors.woodPillLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.weekend_rounded,
              size: 16,
              color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: isDark ? AppColors.woodLight : AppColors.woodPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isArabic
                      ? 'جاري الاستعلام من قاعدة البيانات...'
                      : 'Querying factory database...',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Action Navigation Handler
  // ---------------------------------------------------------------------------
  void _handleActionNavigation(BuildContext context, ChatActionType action) {
    switch (action) {
      case ChatActionType.viewOrders:
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const OrdersListScreen()));
        break;
      case ChatActionType.viewManufacturing:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ManufacturingOrdersScreen()),
        );
        break;
      case ChatActionType.viewInventory:
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const InventoryScreen()));
        break;
      case ChatActionType.viewCosting:
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const CostAnalysisScreen()));
        break;
      case ChatActionType.viewQc:
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const QualityChecksScreen()));
        break;
      case ChatActionType.none:
        break;
    }
  }

  // ---------------------------------------------------------------------------
  // Smart Suggestions Carousel
  // ---------------------------------------------------------------------------
  Widget _buildSuggestionsRow({
    required List<String> suggestions,
    required bool isDark,
    required ValueChanged<String> onSelect,
  }) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: suggestions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final q = suggestions[index];
          return ActionChip(
            backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
            side: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
            label: Text(
              q,
              style: TextStyle(
                fontSize: 11,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            onPressed: () => onSelect(q),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Input Bar
  // ---------------------------------------------------------------------------
  Widget _buildInputBar(
    BuildContext context, {
    required bool isDark,
    required bool isArabic,
    required ValueChanged<String> onSend,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _inputController,
                textInputAction: TextInputAction.send,
                onSubmitted: (val) {
                  if (val.trim().isNotEmpty) onSend(val);
                },
                decoration: InputDecoration(
                  hintText: isArabic
                      ? 'اسأل المساعد عن الأوامر، الخامات، أو التكاليف...'
                      : 'Ask about orders, materials, or costs...',
                  hintStyle: const TextStyle(fontSize: 12),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                    borderSide: BorderSide(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: isDark
                    ? AppColors.darkButtonBg
                    : AppColors.lightButtonBg,
                foregroundColor: isDark
                    ? AppColors.darkButtonFg
                    : AppColors.lightButtonFg,
              ),
              icon: const Icon(Icons.send_rounded, size: 18),
              onPressed: () {
                if (_inputController.text.trim().isNotEmpty) {
                  onSend(_inputController.text);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmClearHistory(BuildContext context, bool isArabic) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isArabic ? 'مسح سجل المحادثة' : 'Clear Chat History'),
        content: Text(
          isArabic
              ? 'هل ترغب في مسح سجل المحادثات المخزنة محلياً؟'
              : 'Do you want to clear stored local conversation messages?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AiChatProvider>().clearHistory(isArabic);
              Navigator.of(ctx).pop();
            },
            child: Text(isArabic ? 'مسح' : 'Clear'),
          ),
        ],
      ),
    );
  }
}
