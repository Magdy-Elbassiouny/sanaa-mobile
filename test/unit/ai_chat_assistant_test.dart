import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:furniflow_ai/core/database/app_database.dart';
import 'package:furniflow_ai/data/repositories/furniflow_repository_impl.dart';
import 'package:furniflow_ai/data/services/local_rule_intent_ai_service.dart';
import 'package:furniflow_ai/domain/entities/chat_message.dart';
import 'package:furniflow_ai/domain/entities/user_role.dart';
import 'package:furniflow_ai/presentation/providers/ai_chat_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  setUpAll(() async {
    await initializeDateFormatting('ar', null);
  });

  late AppDatabase appDb;
  late FurniFlowRepositoryImpl repository;
  late LocalRuleIntentAiService aiService;

  setUp(() async {
    appDb = AppDatabase.instance;
    final inMemDb = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await appDb.createTables(db);
          await appDb.seedInitialFactoryData(db);
        },
      ),
    );
    appDb.setDatabaseForTesting(inMemDb);
    repository = FurniFlowRepositoryImpl(appDatabase: appDb);
    aiService = LocalRuleIntentAiService();
  });

  group('UserRole & Permissions', () {
    test('Verifies financial permission boundaries across demo roles', () {
      expect(UserRole.factoryManager.canViewFinancials, isTrue);
      expect(UserRole.accountant.canViewFinancials, isTrue);
      expect(UserRole.productionSupervisor.canViewFinancials, isFalse);
      expect(UserRole.warehouseKeeper.canViewFinancials, isFalse);
    });

    test('Verifies inventory permission boundaries across demo roles', () {
      expect(UserRole.factoryManager.canViewInventory, isTrue);
      expect(UserRole.warehouseKeeper.canViewInventory, isTrue);
      expect(UserRole.productionSupervisor.canViewInventory, isTrue);
      expect(UserRole.accountant.canViewInventory, isFalse);
    });
  });

  group('ChatMessage & Action Metadata', () {
    test('Serializes and deserializes ChatMessage with metadata', () {
      final original = ChatMessage(
        id: 'msg-001',
        text: 'Test message with metadata',
        isUser: false,
        timestamp: DateTime(2026, 10, 11, 10, 0),
        metadata: const ChatActionMetadata(
          actionType: ChatActionType.viewOrders,
          actionLabelAr: 'عرض الطلبات',
          actionLabelEn: 'View Orders',
          statHighlights: {'Orders': '34'},
        ),
      );

      final map = original.toMap();
      final restored = ChatMessage.fromMap(map);

      expect(restored.id, equals('msg-001'));
      expect(restored.text, equals('Test message with metadata'));
      expect(restored.isUser, isFalse);
      expect(restored.metadata, isNotNull);
      expect(restored.metadata!.actionType, equals(ChatActionType.viewOrders));
      expect(restored.metadata!.actionLabelEn, equals('View Orders'));
      expect(restored.metadata!.statHighlights?['Orders'], equals('34'));
    });
  });

  group('LocalRuleIntentAiService Queries', () {
    test('Answers active orders query in Arabic and English', () async {
      final resAr = await aiService.processQuery(
        userQuery: 'ما هي الطلبات النشطة اليوم؟',
        isArabic: true,
        currentRole: UserRole.factoryManager,
        repository: repository,
      );
      expect(resAr.text.contains('قيد التصنيع'), isTrue);
      expect(resAr.metadata?.actionType, equals(ChatActionType.viewOrders));

      final resEn = await aiService.processQuery(
        userQuery: "What are today's active orders?",
        isArabic: false,
        currentRole: UserRole.factoryManager,
        repository: repository,
      );
      expect(resEn.text.contains('orders in active production'), isTrue);
      expect(resEn.metadata?.actionType, equals(ChatActionType.viewOrders));
    });

    test('Answers delayed orders query in Arabic and English', () async {
      final resAr = await aiService.processQuery(
        userQuery: 'ما هي الطلبات المتأخرة؟',
        isArabic: true,
        currentRole: UserRole.factoryManager,
        repository: repository,
      );
      expect(resAr.metadata?.actionType, equals(ChatActionType.viewOrders));

      final resEn = await aiService.processQuery(
        userQuery: 'Which orders are delayed?',
        isArabic: false,
        currentRole: UserRole.factoryManager,
        repository: repository,
      );
      expect(resEn.metadata?.actionType, equals(ChatActionType.viewOrders));
    });

    test('Answers low materials query in Arabic and English', () async {
      final resAr = await aiService.processQuery(
        userQuery: 'ما هي الخامات التي قاربت على النفاد؟',
        isArabic: true,
        currentRole: UserRole.warehouseKeeper,
        repository: repository,
      );
      expect(resAr.metadata?.actionType, equals(ChatActionType.viewInventory));

      final resEn = await aiService.processQuery(
        userQuery: 'Which materials are running low?',
        isArabic: false,
        currentRole: UserRole.warehouseKeeper,
        repository: repository,
      );
      expect(resEn.metadata?.actionType, equals(ChatActionType.viewInventory));
    });

    test(
      'Restricts financial profit query if current role lacks financial permission',
      () async {
        // Production Supervisor role cannot view profit
        final resSupervisor = await aiService.processQuery(
          userQuery: 'ما هو الربح التقديري هذا الشهر؟',
          isArabic: true,
          currentRole: UserRole.productionSupervisor,
          repository: repository,
        );
        expect(resSupervisor.text.contains('لا تسمح بالوصول'), isTrue);

        // Factory Manager CAN view profit
        final resManager = await aiService.processQuery(
          userQuery: 'What is the estimated profit this month?',
          isArabic: false,
          currentRole: UserRole.factoryManager,
          repository: repository,
        );
        expect(resManager.text.contains('Profitability Analysis'), isTrue);
        expect(
          resManager.metadata?.actionType,
          equals(ChatActionType.viewCosting),
        );
      },
    );

    test(
      'Identifies manufacturing bottleneck stage in Arabic and English',
      () async {
        final resAr = await aiService.processQuery(
          userQuery: 'أي مرحلة إنتاجية تشهد أكبر تأخير؟',
          isArabic: true,
          currentRole: UserRole.factoryManager,
          repository: repository,
        );
        expect(resAr.text.contains('المرحلة الأكثر تكدساً'), isTrue);
        expect(
          resAr.metadata?.actionType,
          equals(ChatActionType.viewManufacturing),
        );

        final resEn = await aiService.processQuery(
          userQuery: 'Which manufacturing stage has the most delays?',
          isArabic: false,
          currentRole: UserRole.factoryManager,
          repository: repository,
        );
        expect(resEn.text.contains('production bottleneck'), isTrue);
        expect(
          resEn.metadata?.actionType,
          equals(ChatActionType.viewManufacturing),
        );
      },
    );

    test('Returns top selling furniture models', () async {
      final res = await aiService.processQuery(
        userQuery: 'Show me the top-selling furniture products.',
        isArabic: false,
        currentRole: UserRole.factoryManager,
        repository: repository,
      );
      expect(res.text.contains('Top-selling furniture'), isTrue);
      expect(res.metadata?.actionType, equals(ChatActionType.viewOrders));
    });

    test(
      'Gracefully handles unsupported questions without inventing answers',
      () async {
        final res = await aiService.processQuery(
          userQuery: 'What is the capital of France and how to make pizza?',
          isArabic: false,
          currentRole: UserRole.factoryManager,
          repository: repository,
        );
        expect(
          res.text.contains('offline Factory Operations Assistant'),
          isTrue,
        );
        expect(res.metadata, isNull);
      },
    );
  });

  group('Chat SQLite Persistence & Provider', () {
    test('Persists and clears chat messages in SQLite repository', () async {
      final msg1 = ChatMessage(
        id: 'msg-1',
        text: 'Hello assistant',
        isUser: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      );
      final msg2 = ChatMessage(
        id: 'msg-2',
        text: 'Hello, how can I help?',
        isUser: false,
        timestamp: DateTime.now(),
      );

      await repository.saveChatMessage(msg1);
      await repository.saveChatMessage(msg2);

      final history = await repository.getChatHistory();
      expect(history.length, equals(2));
      expect(history[0].id, equals('msg-1'));
      expect(history[1].id, equals('msg-2'));

      await repository.clearChatHistory();
      final cleared = await repository.getChatHistory();
      expect(cleared.isEmpty, isTrue);
    });

    test(
      'AiChatProvider manages message dispatch and thinking state',
      () async {
        final provider = AiChatProvider(
          repository: repository,
          aiService: aiService,
        );

        await provider.loadChatHistory(true);
        expect(provider.messages.isNotEmpty, isTrue); // Seeds initial greeting

        await provider.sendUserMessage('ما هي الطلبات النشطة اليوم؟', true);
        expect(provider.messages.length, greaterThanOrEqualTo(3));
        expect(provider.isThinking, isFalse);
      },
    );
  });
}
