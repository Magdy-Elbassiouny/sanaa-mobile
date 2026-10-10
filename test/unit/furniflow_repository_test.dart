import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:furniflow_ai/core/database/app_database.dart';
import 'package:furniflow_ai/data/repositories/furniflow_repository_impl.dart';
import 'package:furniflow_ai/domain/entities/customer.dart';
import 'package:furniflow_ai/domain/entities/sales_order.dart';
import 'package:furniflow_ai/domain/entities/stock_move.dart';
import 'package:furniflow_ai/domain/entities/quality_check.dart';
import 'package:furniflow_ai/domain/entities/cost_ledger.dart';
import 'package:furniflow_ai/domain/entities/work_order.dart';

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

  test('FurniFlow repository returns exact approved factory metrics', () async {
    final metrics = await repository.getDashboardMetrics();
    expect(metrics['totalOrders'], equals(128));
    expect(metrics['inProduction'], equals(34));
  });

  test(
    'Retrieves seeded products and calculates BOM costs with wood loss factor',
    () async {
      final products = await repository.getProducts();
      expect(products.isNotEmpty, isTrue);

      final bedroom = products.firstWhere((p) => p.sku == 'FURN-BED-001');
      expect(bedroom.basePrice, equals(85000.0));

      final bom = await repository.getBomForProduct(bedroom.id);
      expect(bom, isNotNull);
      expect(bom!.items.isNotEmpty, isTrue);

      // Verify Beechwood timber line has 7% scrap tolerance
      final beechwoodItem = bom.items.firstWhere(
        (i) => i.materialNameAr.contains('زان'),
      );
      expect(beechwoodItem.scrapFactorPercent, equals(7.0));
      expect(beechwoodItem.lineCost, greaterThan(0.0));
    },
  );

  test(
    'Creates a new Sales Order and auto-generates Manufacturing Order with 6 routing steps',
    () async {
      final products = await repository.getProducts();
      final product = products.first;

      final customer = Customer(
        id: 'cust-test-01',
        name: 'معرض الإيمان للأثاث بالمنصورة',
        phone: '01011122233',
        city: 'المنصورة',
        address: 'شارع الجيش',
        customerType: 'Showroom',
        createdAt: DateTime.now(),
      );

      await repository.createSalesOrder(
        customer: customer,
        product: product,
        quantity: 1,
        advancePayment: 30000.0,
        promisedDate: DateTime.now().add(const Duration(days: 30)),
        notes: 'طلب اختبار كامل',
      );

      final metrics = await repository.getDashboardMetrics();
      expect(metrics['totalOrders'], equals(129));
      expect(metrics['inProduction'], equals(35));

      final mos = await repository.getManufacturingOrders();
      expect(mos.isNotEmpty, isTrue);

      final latestMo = mos.first;
      expect(latestMo.workOrders.length, equals(6));
      expect(
        latestMo.workOrders.first.workCenter,
        equals(WorkCenterType.carpentry),
      );
    },
  );

  test('Updates Sales Order status lifecycle', () async {
    final orders = await repository.getSalesOrders();
    final order = orders.first;

    await repository.updateOrderStatus(order.id, OrderStatus.readyForDelivery);
    final updated = await repository.getSalesOrderById(order.id);
    expect(updated!.status, equals(OrderStatus.readyForDelivery));
  });

  test(
    'Records stock moves and automatically updates inventory current stock',
    () async {
      final materials = await repository.getRawMaterials();
      final beechwood = materials.firstWhere((m) => m.code == 'TIM-BEECH-01');
      final initialStock = beechwood.currentStock;

      final move = StockMove(
        id: 'move-test-01',
        materialId: beechwood.id,
        moveType: StockMoveType.inboundReceipt,
        quantity: 5.0,
        costPerUnit: beechwood.averageCost,
        timestamp: DateTime.now(),
        recordedBy: 'أمين مخزن دمياط',
      );

      await repository.recordStockMove(move);

      final refreshedMaterials = await repository.getRawMaterials();
      final updatedBeechwood = refreshedMaterials.firstWhere(
        (m) => m.id == beechwood.id,
      );
      expect(updatedBeechwood.currentStock, equals(initialStock + 5.0));
    },
  );

  test('Records Quality Control inspection with Defect Code', () async {
    final check = QualityCheck(
      id: 'qc-test-01',
      moId: 'mo-001',
      inspectorName: 'مهندس الجودة أحمد سالم',
      result: QcResult.rework,
      defectCode: 'DEF-PAINT-ORANGE-PEEL',
      notes: 'تسييل في طبقة الورنيش النهائية بالوجه الخلفي للسرير',
      timestamp: DateTime.now(),
    );

    await repository.recordQualityCheck(check);

    final allChecks = await repository.getQualityChecks();
    expect(allChecks.any((c) => c.id == 'qc-test-01'), isTrue);
  });

  test('Records Cost Ledger entry and updates MO actual cost', () async {
    final entry = CostLedger(
      id: 'cost-test-01',
      moId: 'mo-001',
      category: CostCategory.rawMaterial,
      amount: 4500.0,
      description: 'شراء قشرة أرو إضافية',
      timestamp: DateTime.now(),
    );

    await repository.recordCostEntry(entry);

    final mo = await repository.getManufacturingOrderById('mo-001');
    expect(mo!.actualCost, greaterThan(96200.0));
  });

  test(
    'Generates specialized AI industrial insights for Damietta furniture manufacturing',
    () async {
      final insights = await repository.getAiInsights();
      expect(insights.length, greaterThanOrEqualTo(3));
      expect(insights.any((i) => i.estimatedSavingsEgp > 0), isTrue);
    },
  );
}
