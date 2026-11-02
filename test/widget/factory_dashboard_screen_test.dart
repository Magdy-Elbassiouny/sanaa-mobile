import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:furniflow_ai/core/constants/app_colors.dart';
import 'package:furniflow_ai/core/localization/app_localizations.dart';
import 'package:furniflow_ai/core/localization/locale_provider.dart';
import 'package:furniflow_ai/core/theme/app_theme.dart';
import 'package:furniflow_ai/core/theme/theme_provider.dart';
import 'package:furniflow_ai/domain/entities/customer.dart';
import 'package:furniflow_ai/domain/entities/manufacturing_order.dart';
import 'package:furniflow_ai/domain/entities/money.dart';
import 'package:furniflow_ai/domain/entities/raw_material.dart';
import 'package:furniflow_ai/domain/entities/sales_order.dart';
import 'package:furniflow_ai/domain/repositories/furniflow_repository.dart';
import 'package:furniflow_ai/presentation/providers/factory_dashboard_provider.dart';
import 'package:furniflow_ai/presentation/screens/dashboard/factory_dashboard_screen.dart';

/// In-memory repository covering only what the dashboard reads.
class _FakeRepository extends Fake implements FurniFlowRepository {
  Completer<void>? gate;
  Object? failWith;
  List<SalesOrder> orders = [];
  List<RawMaterial> materials = [];
  int metricsCalls = 0;

  @override
  Future<Map<String, dynamic>> getDashboardMetrics() async {
    metricsCalls++;
    if (gate != null) await gate!.future;
    if (failWith != null) throw failWith!;
    return {
      'totalOrders': orders.length,
      'inProduction': orders
          .where((o) => o.status == OrderStatus.inProduction)
          .length,
      'readyOrders': 0,
      'deliveredOrders': 0,
      'activeWorkOrders': 0,
    };
  }

  @override
  Future<List<SalesOrder>> getSalesOrders() async => orders;

  @override
  Future<List<ManufacturingOrder>> getManufacturingOrders() async => [];

  @override
  Future<List<RawMaterial>> getRawMaterials() async => materials;
}

SalesOrder _order(String n, OrderStatus status, DateTime promised) {
  return SalesOrder(
    id: 'so-$n',
    orderNumber: 'SO-$n',
    customerId: 'c1',
    totalAmount: Money.fromEgp(125000),
    advancePayment: Money.fromEgp(50000),
    remainingBalance: Money.fromEgp(75000),
    status: status,
    orderDate: DateTime(2026, 1, 1),
    promisedDeliveryDate: promised,
    customer: Customer(
      id: 'c1',
      name: 'Al-Nour Furniture Gallery',
      phone: '0100',
      city: 'Damietta',
      address: '',
      customerType: 'retail',
      createdAt: DateTime(2026, 1, 1),
    ),
  );
}

RawMaterial _material(double stock, double min) {
  return RawMaterial(
    id: 'rm-$stock',
    code: 'RM',
    nameAr: 'زان',
    nameEn: 'Beech',
    category: 'wood',
    unit: 'm3',
    currentStock: stock,
    minThreshold: min,
    averageCost: Money.fromEgp(1),
    updatedAt: DateTime(2026, 1, 1),
  );
}

void main() {
  late _FakeRepository repo;

  setUp(() => repo = _FakeRepository());

  Widget buildDashboard({
    Locale locale = const Locale('ar'),
    ThemeMode themeMode = ThemeMode.light,
    double textScale = 1.0,
  }) {
    final themeProvider = ThemeProvider()..setThemeMode(themeMode);
    final localeProvider = LocaleProvider()..setLocale(locale);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: localeProvider),
        ChangeNotifierProvider(
          create: (_) => FactoryDashboardProvider(repository: repo),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        locale: locale,
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const FactoryDashboardScreen(),
      ),
    );
  }

  Future<void> setPhoneSize(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('Loading shows placeholders instead of zero values', (
    tester,
  ) async {
    repo.gate = Completer<void>();
    await tester.pumpWidget(buildDashboard());
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('لا توجد طلبات بعد'), findsNothing);

    repo.gate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('Error state shows message and Retry reloads data', (
    tester,
  ) async {
    repo.failWith = Exception('db locked');
    repo.orders = [_order('1', OrderStatus.inProduction, DateTime(2099, 1, 1))];
    await tester.pumpWidget(buildDashboard());
    await tester.pumpAndSettle();

    expect(find.text('تعذّر تحميل بيانات لوحة التحكم'), findsOneWidget);
    expect(find.text('إنشاء طلب جديد +'), findsNothing);

    repo.failWith = null;
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();

    expect(repo.metricsCalls, 2);
    expect(find.text('تعذّر تحميل بيانات لوحة التحكم'), findsNothing);
    expect(find.text('SO-1'), findsOneWidget);
  });

  testWidgets('Empty data offers a Create First Order action', (tester) async {
    await tester.pumpWidget(buildDashboard(locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('No orders yet'), findsOneWidget);
    expect(find.text('Create First Order'), findsOneWidget);
    expect(find.text('Create New Order +'), findsOneWidget);
  });

  testWidgets('Populated data shows real counts and the delayed alert', (
    tester,
  ) async {
    repo.orders = [
      _order('1', OrderStatus.inProduction, DateTime(2020, 1, 1)),
      _order('2', OrderStatus.inProduction, DateTime(2099, 1, 1)),
      _order('3', OrderStatus.delivered, DateTime(2020, 1, 1)),
    ];
    repo.materials = [_material(1, 5), _material(10, 5)];
    await tester.pumpWidget(buildDashboard(locale: const Locale('en')));
    await tester.pumpAndSettle();

    final provider = Provider.of<FactoryDashboardProvider>(
      tester.element(find.byType(FactoryDashboardScreen)),
      listen: false,
    );
    expect(provider.delayedOrdersCount, 1); // delivered late order excluded
    expect(provider.lowStockMaterialsCount, 1);

    expect(
      find.text('Orders past their promised delivery date: 1'),
      findsOneWidget,
    );
    expect(find.text('SO-1'), findsOneWidget);
    // No fabricated savings claim.
    expect(find.textContaining('3,420'), findsNothing);
    expect(find.text('Explore Material Saving Opportunities'), findsOneWidget);
  });

  testWidgets('Header title follows reading direction in AR and EN', (
    tester,
  ) async {
    await setPhoneSize(tester);

    await tester.pumpWidget(buildDashboard(locale: const Locale('en')));
    await tester.pumpAndSettle();
    final enTitle = tester.getRect(find.text('Factory Dashboard'));
    expect(enTitle.left, lessThan(180)); // LTR: starts near the left edge

    await tester.pumpWidget(buildDashboard(locale: const Locale('ar')));
    await tester.pumpAndSettle();
    final arTitle = tester.getRect(find.text('لوحة تحكم المصنع'));
    expect(arTitle.right, greaterThan(180)); // RTL: starts near the right edge
  });

  testWidgets('Dark mode uses the dark walnut background', (tester) async {
    await tester.pumpWidget(buildDashboard(themeMode: ThemeMode.dark));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(FactoryDashboardScreen));
    expect(Theme.of(context).scaffoldBackgroundColor, AppColors.darkBackground);
    expect(Theme.of(context).colorScheme.surface, AppColors.darkSurface);
  });

  for (final scale in [1.3, 1.5, 2.0]) {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      testWidgets(
        'No overflow at ${scale}x text on a 360px phone (${locale.languageCode})',
        (tester) async {
          await setPhoneSize(tester);
          repo.orders = [
            _order('2026-0001', OrderStatus.readyForDelivery, DateTime(2020)),
            _order('2026-0002', OrderStatus.inProduction, DateTime(2099)),
          ];
          repo.materials = [_material(1, 5)];

          await tester.pumpWidget(
            buildDashboard(locale: locale, textScale: scale),
          );
          await tester.pumpAndSettle();

          // RenderFlex overflows are reported as exceptions and fail the test.
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
