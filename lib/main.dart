import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'core/database/app_database.dart';
import 'core/localization/app_localizations.dart';
import 'core/localization/locale_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'data/repositories/furniflow_repository_impl.dart';
import 'data/services/local_rule_intent_ai_service.dart';
import 'presentation/navigation/furniflow_navigation_shell.dart';
import 'presentation/providers/ai_assistant_provider.dart';
import 'presentation/providers/ai_chat_provider.dart';
import 'presentation/providers/costing_provider.dart';
import 'presentation/providers/factory_dashboard_provider.dart';
import 'presentation/providers/inventory_provider.dart';
import 'presentation/providers/manufacturing_provider.dart';
import 'presentation/providers/more_hub_provider.dart';
import 'presentation/providers/bom_simulator_provider.dart';
import 'presentation/providers/furniture_configurator_provider.dart';
import 'presentation/providers/pulse_alerts_provider.dart';
import 'presentation/providers/purchasing_provider.dart';
import 'presentation/providers/quality_provider.dart';
import 'presentation/providers/sales_orders_provider.dart';
import 'presentation/providers/user_role_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SQLite for Desktop (Windows, macOS, Linux)
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Pre-initialize preferences and database
  final prefs = await SharedPreferences.getInstance();
  final repository = FurniFlowRepositoryImpl(appDatabase: AppDatabase.instance);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(prefs: prefs)),
        ChangeNotifierProvider(create: (_) => LocaleProvider(prefs: prefs)),
        ChangeNotifierProvider(create: (_) => UserRoleProvider()),
        ChangeNotifierProvider(
          create: (_) => FactoryDashboardProvider(repository: repository),
        ),
        ChangeNotifierProvider(
          create: (_) => SalesOrdersProvider(repository: repository),
        ),
        ChangeNotifierProvider(
          create: (_) => ManufacturingProvider(repository: repository),
        ),
        ChangeNotifierProvider(
          create: (_) => InventoryProvider(repository: repository),
        ),
        ChangeNotifierProvider(
          create: (_) => QualityProvider(repository: repository),
        ),
        ChangeNotifierProvider(
          create: (_) => CostingProvider(repository: repository),
        ),
        ChangeNotifierProvider(
          create: (_) => AiAssistantProvider(repository: repository),
        ),
        ChangeNotifierProvider(
          create: (_) => AiChatProvider(
            repository: repository,
            aiService: LocalRuleIntentAiService(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => MoreHubProvider(repository: repository),
        ),
        ChangeNotifierProvider(
          create: (_) => FurnitureConfiguratorProvider(repository: repository),
        ),
        ChangeNotifierProvider(
          create: (_) => BomSimulatorProvider(repository: repository),
        ),
        ChangeNotifierProvider(
          create: (_) => PulseAlertsProvider(repository: repository),
        ),
        ChangeNotifierProvider(
          create: (_) => PurchasingProvider(repository: repository),
        ),
      ],
      child: const FurniFlowApp(),
    ),
  );
}

class FurniFlowApp extends StatelessWidget {
  const FurniFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();

    return MaterialApp(
      title: 'FurniFlow AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      locale: localeProvider.locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const FurniFlowNavigationShell(),
    );
  }
}
