import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:furniflow_ai/core/constants/app_colors.dart';
import 'package:furniflow_ai/core/database/app_database.dart';
import 'package:furniflow_ai/core/localization/locale_provider.dart';
import 'package:furniflow_ai/core/theme/theme_provider.dart';
import 'package:furniflow_ai/data/repositories/furniflow_repository_impl.dart';
import 'package:furniflow_ai/domain/entities/user_role.dart';
import 'package:furniflow_ai/main.dart';
import 'package:furniflow_ai/presentation/navigation/furniflow_navigation_bar.dart';
import 'package:furniflow_ai/presentation/navigation/furniflow_navigation_shell.dart';
import 'package:furniflow_ai/presentation/navigation/navigation_destinations.dart';
import 'package:furniflow_ai/presentation/providers/ai_assistant_provider.dart';
import 'package:furniflow_ai/presentation/providers/costing_provider.dart';
import 'package:furniflow_ai/presentation/providers/factory_dashboard_provider.dart';
import 'package:furniflow_ai/presentation/providers/inventory_provider.dart';
import 'package:furniflow_ai/presentation/providers/manufacturing_provider.dart';
import 'package:furniflow_ai/presentation/providers/more_hub_provider.dart';
import 'package:furniflow_ai/presentation/providers/bom_simulator_provider.dart';
import 'package:furniflow_ai/presentation/providers/furniture_configurator_provider.dart';
import 'package:furniflow_ai/presentation/providers/pulse_alerts_provider.dart';
import 'package:furniflow_ai/presentation/providers/purchasing_provider.dart';
import 'package:furniflow_ai/presentation/providers/quality_provider.dart';
import 'package:furniflow_ai/presentation/providers/sales_orders_provider.dart';
import 'package:furniflow_ai/presentation/providers/user_role_provider.dart';
import 'package:furniflow_ai/presentation/screens/dashboard/factory_dashboard_screen.dart';

import '../helpers/dashboard_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late AppDatabase appDb;
  late FurniFlowRepositoryImpl repository;
  late Database currentDb;

  setUp(() async {
    appDb = AppDatabase.instance;
    currentDb = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, version) async {
          await appDb.createTables(db);
          await appDb.seedInitialFactoryData(db);
        },
      ),
    );
    appDb.setDatabaseForTesting(currentDb);
    repository = FurniFlowRepositoryImpl(appDatabase: appDb);
  });

  tearDown(() async {
    await currentDb.close();
  });

  Widget buildTestShell({
    Locale locale = const Locale('ar'),
    ThemeMode themeMode = ThemeMode.light,
    UserRole initialRole = UserRole.factoryManager,
  }) {
    final userRoleProvider = UserRoleProvider();
    userRoleProvider.setRole(initialRole);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider.value(value: userRoleProvider),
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
    );
  }

  group('Navigation Destinations Configuration', () {
    test('Defines the exact five required primary tabs with icons', () {
      expect(NavigationDestinations.items.length, 5);

      final tabs = NavigationDestinations.items.map((i) => i.tab).toList();
      expect(tabs, [
        FurniFlowTab.home,
        FurniFlowTab.orders,
        FurniFlowTab.production,
        FurniFlowTab.inventory,
        FurniFlowTab.more,
      ]);

      expect(NavigationDestinations.items[0].icon, Icons.dashboard_rounded);
      expect(NavigationDestinations.items[1].icon, Icons.receipt_long_rounded);
      expect(
        NavigationDestinations.items[2].icon,
        Icons.precision_manufacturing_rounded,
      );
      expect(NavigationDestinations.items[3].icon, Icons.inventory_2_rounded);
      expect(NavigationDestinations.items[4].icon, Icons.grid_view_rounded);
    });

    test('Provides bilingual labels in Arabic and English', () {
      final home = NavigationDestinations.items[0];
      expect(home.getLocalizedLabel(true), 'الرئيسية');
      expect(home.getLocalizedLabel(false), 'Home');

      final more = NavigationDestinations.items[4];
      expect(more.getLocalizedLabel(true), 'المزيد');
      expect(more.getLocalizedLabel(false), 'More');
    });
  });

  group('FurniFlowNavigationBar Standalone Widget', () {
    testWidgets('Renders all 5 destinations and triggers selection callback', (
      tester,
    ) async {
      int selected = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: FurniFlowNavigationBar(
              currentIndex: selected,
              onItemSelected: (idx) => selected = idx,
              isDark: false,
              isArabic: true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.dashboard_rounded), findsOneWidget);
      expect(find.byIcon(Icons.receipt_long_rounded), findsOneWidget);
      expect(
        find.byIcon(Icons.precision_manufacturing_rounded),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.inventory_2_rounded), findsOneWidget);
      expect(find.byIcon(Icons.grid_view_rounded), findsOneWidget);

      // Tap Orders tab (index 1)
      await tester.tap(find.byIcon(Icons.receipt_long_rounded));
      expect(selected, 1);

      // Tap More tab (index 4)
      await tester.tap(find.byIcon(Icons.grid_view_rounded));
      expect(selected, 4);
    });

    testWidgets('Respects approved dark palette tokens', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: FurniFlowNavigationBar(
              currentIndex: 2,
              onItemSelected: (_) {},
              isDark: true,
              isArabic: false,
            ),
          ),
        ),
      );

      final container = tester.widget<Container>(find.byType(Container).first);
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.color, AppColors.navDarkSurface);
      expect(decoration.border?.top.color, AppColors.navDarkBorder);
    });
  });

  group('FurniFlowNavigationShell Integration', () {
    testWidgets('Shell mounts and allows switching between tabs', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestShell());
      await tester.pump();
      await waitForDashboardLoad(tester);

      // Initially on Tab 0 (Dashboard)
      expect(find.byIcon(Icons.dashboard_rounded), findsWidgets);
      final provider = Provider.of<FactoryDashboardProvider>(
        tester.element(find.byType(FactoryDashboardScreen)),
        listen: false,
      );
      expect(find.text(provider.inProductionCount.toString()), findsWidgets);

      // Tap on Tab 4 (More)
      await tester.tap(find.byIcon(Icons.grid_view_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // More screen is visible
      expect(find.text('عمليات وتشغيل المصنع'), findsOneWidget);
      expect(find.text('الإدارة المالية والتجارية'), findsOneWidget);

      // Programmatic switch back to Tab 0
      final context = tester.element(find.byType(FurniFlowNavigationShell));
      FurniFlowNavigationShell.switchToTab(context, 0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(provider.inProductionCount.toString()), findsWidgets);
      await tester.pump(const Duration(milliseconds: 500));
    });

    testWidgets('More screen filters modules based on UserRole permissions', (
      tester,
    ) async {
      // Plant Production Supervisor role
      await tester.pumpWidget(
        buildTestShell(initialRole: UserRole.productionSupervisor),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Navigate to More screen
      await tester.tap(find.byIcon(Icons.grid_view_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Supervisor should NOT see CRM or Purchasing modules
      expect(find.text('العملاء والمعارض (CRM)'), findsNothing);
      expect(find.text('المشتريات والموردين (PO)'), findsNothing);

      // But should see QC and Barcode scanner
      expect(find.text('مراقبة الجودة وفحص العيوب'), findsOneWidget);
      expect(find.text('ماسح الباركود وQR للشحن'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
    });
  });
}
