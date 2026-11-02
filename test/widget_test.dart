import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:furniflow_ai/core/database/app_database.dart';
import 'package:furniflow_ai/core/localization/locale_provider.dart';
import 'package:furniflow_ai/core/theme/theme_provider.dart';
import 'package:furniflow_ai/data/repositories/furniflow_repository_impl.dart';
import 'package:furniflow_ai/main.dart';
import 'package:furniflow_ai/presentation/providers/ai_assistant_provider.dart';
import 'package:furniflow_ai/presentation/providers/bom_simulator_provider.dart';
import 'package:furniflow_ai/presentation/providers/costing_provider.dart';
import 'package:furniflow_ai/presentation/providers/factory_dashboard_provider.dart';
import 'package:furniflow_ai/presentation/providers/furniture_configurator_provider.dart';
import 'package:furniflow_ai/presentation/providers/inventory_provider.dart';
import 'package:furniflow_ai/presentation/providers/manufacturing_provider.dart';
import 'package:furniflow_ai/presentation/providers/more_hub_provider.dart';
import 'package:furniflow_ai/presentation/providers/pulse_alerts_provider.dart';
import 'package:furniflow_ai/presentation/providers/purchasing_provider.dart';
import 'package:furniflow_ai/presentation/providers/quality_provider.dart';
import 'package:furniflow_ai/presentation/providers/sales_orders_provider.dart';
import 'package:furniflow_ai/presentation/providers/user_role_provider.dart';
import 'package:furniflow_ai/presentation/screens/dashboard/factory_dashboard_screen.dart';

import 'helpers/dashboard_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late AppDatabase appDb;
  late FurniFlowRepositoryImpl repository;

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
  });

  testWidgets(
    'FurniFlow AI Factory Dashboard renders with approved metrics and UI elements',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ThemeProvider()),
            ChangeNotifierProvider(create: (_) => LocaleProvider()),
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

      await tester.pump();
      await waitForDashboardLoad(tester);

      // Verify Factory Dashboard metrics rendered dynamically from the database
      final provider = Provider.of<FactoryDashboardProvider>(
        tester.element(find.byType(FactoryDashboardScreen)),
        listen: false,
      );
      expect(provider.totalOrdersCount, greaterThan(0));
      expect(find.text(provider.inProductionCount.toString()), findsWidgets);
      expect(find.text(provider.totalOrdersCount.toString()), findsWidgets);
    },
  );
}
