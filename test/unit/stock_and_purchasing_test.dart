import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:furniflow_ai/core/database/database_tables.dart';
import 'package:furniflow_ai/core/database/app_database.dart';
import 'package:furniflow_ai/data/repositories/furniflow_repository_impl.dart';
import 'package:furniflow_ai/domain/entities/money.dart';
import 'package:furniflow_ai/domain/entities/order_bom.dart';
import 'package:furniflow_ai/domain/entities/purchase_request.dart';
import 'package:furniflow_ai/domain/entities/pulse_alert.dart';
import 'package:furniflow_ai/domain/entities/stock_move.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Database db;
  late AppDatabase appDatabase;
  late FurniFlowRepositoryImpl repository;

  setUp(() async {
    db = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 3,
        onCreate: (db, version) async {
          await AppDatabase.instance.createTables(db);
        },
      ),
    );
    appDatabase = AppDatabase.instance;
    appDatabase.setDatabaseForTesting(db);
    repository = FurniFlowRepositoryImpl(appDatabase: appDatabase);

    // Insert sample customer & sales order
    await db.insert(DatabaseTables.tableCustomers, {
      'id': 'cust-01',
      'name': 'معرض الأثاث الحديث',
      'phone': '01012345678',
      'city': 'Damietta',
      'address': 'دمياط الجديدة',
      'customer_type': 'wholesale',
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert(DatabaseTables.tableProducts, {
      'id': 'prod-01',
      'sku': 'CHR-01',
      'name_ar': 'كرسي سفرة كلاسيك',
      'name_en': 'Classic Dining Chair',
      'category': 'Chairs',
      'wood_type': 'Beech',
      'dimensions': '50x50x95',
      'base_price': 350000,
      'created_at': DateTime.now().toIso8601String(),
    });

    await db.insert(DatabaseTables.tableSalesOrders, {
      'id': 'so-test-1',
      'order_number': 'SO-999',
      'customer_id': 'cust-01',
      'total_amount': 700000,
      'advance_payment': 350000,
      'remaining_balance': 350000,
      'status': 'confirmed',
      'order_date': DateTime.now().toIso8601String(),
      'promised_delivery_date': DateTime.now().add(const Duration(days: 14)).toIso8601String(),
      'notes': 'طلب مخصص',
    });

    // Insert sample raw material
    await db.insert(DatabaseTables.tableRawMaterials, {
      'id': 'mat-beech',
      'code': 'RM-BEECH',
      'name_ar': 'خشب زان روماني',
      'name_en': 'Romanian Beech',
      'category': 'Wood',
      'unit': 'm3',
      'current_stock': 10.0,
      'min_threshold': 5.0,
      'average_cost': 1000000, // 10,000 EGP in piastres
      'updated_at': DateTime.now().toIso8601String(),
    });
  });

  tearDown(() async {
    await db.close();
  });

  group('Stock Availability & Reservation Math', () {
    test('Calculates available stock taking existing reservations into account', () async {
      // Create approved BOM for order so-test-1 requiring 4.0 m3 of beech wood
      final bom = OrderBom(
        id: 'bom-order-1',
        orderId: 'so-test-1',
        version: 1,
        materialsCost: Money.fromEgp(40000),
        wastePercent: 10.0,
        laborHours: 5.0,
        laborRatePerHour: Money.fromEgp(100),
        laborCost: Money.fromEgp(500),
        overheadPercent: 5.0,
        overheadCost: Money.fromEgp(2025),
        totalCost: Money.fromEgp(42525),
        suggestedPrice: Money.fromEgp(56700),
        targetMarginPercent: 25.0,
        isApproved: true,
        approvedAt: DateTime.now(),
        approvedBy: 'مدير المصنع',
        createdAt: DateTime.now(),
        items: [
          OrderBomItem(
            id: 'item-1',
            orderBomId: 'bom-order-1',
            materialId: 'mat-beech',
            materialNameAr: 'خشب زان روماني',
            materialNameEn: 'Romanian Beech',
            scalingType: BomScalingType.surfaceArea,
            baseQuantity: 4.0,
            scaledQuantity: 4.0,
            wasteFactorPercent: 0.0,
            finalQuantity: 4.0,
            unit: 'm3',
            unitCost: Money.fromEgp(10000),
            lineCost: Money.fromEgp(40000),
          ),
        ],
      );
      await repository.saveOrderBom(bom);

      final availability = await repository.checkMaterialAvailability('so-test-1');
      expect(availability['hasShortage'], isFalse);

      final items = (availability['items'] as List).cast<Map<String, dynamic>>();
      expect(items.first['material_id'], equals('mat-beech'));
      expect(items.first['required_quantity'], equals(4.0));
      expect(items.first['on_hand'], equals(10.0));
      expect(items.first['available_stock'], equals(10.0));
      expect(items.first['status'], equals('available'));
    });

    test('Reserves available stock and detects shortage when requirements exceed available', () async {
      // Create another order so-test-2
      await db.insert(DatabaseTables.tableSalesOrders, {
        'id': 'so-test-2',
        'order_number': 'SO-998',
        'customer_id': 'cust-01',
        'total_amount': 500000,
        'advance_payment': 200000,
        'remaining_balance': 300000,
        'status': 'confirmed',
        'order_date': DateTime.now().toIso8601String(),
        'promised_delivery_date': DateTime.now().add(const Duration(days: 10)).toIso8601String(),
      });

      // Order 1 needs 8.0 m3
      final bom1 = OrderBom(
        id: 'bom-1',
        orderId: 'so-test-1',
        version: 1,
        materialsCost: Money.fromEgp(80000),
        wastePercent: 0.0,
        laborHours: 0.0,
        laborRatePerHour: Money.zero,
        laborCost: Money.zero,
        overheadPercent: 0.0,
        overheadCost: Money.zero,
        totalCost: Money.fromEgp(80000),
        suggestedPrice: Money.fromEgp(100000),
        targetMarginPercent: 20.0,
        isApproved: true,
        createdAt: DateTime.now(),
        items: [
          OrderBomItem(
            id: 'bomi-1',
            orderBomId: 'bom-1',
            materialId: 'mat-beech',
            materialNameAr: 'خشب زان روماني',
            materialNameEn: 'Romanian Beech',
            scalingType: BomScalingType.surfaceArea,
            baseQuantity: 8.0,
            scaledQuantity: 8.0,
            wasteFactorPercent: 0.0,
            finalQuantity: 8.0,
            unit: 'm3',
            unitCost: Money.fromEgp(10000),
            lineCost: Money.fromEgp(80000),
          ),
        ],
      );
      await repository.saveOrderBom(bom1);

      // Reserve stock for Order 1
      await repository.reserveStockForOrder(
        orderId: 'so-test-1',
        actorName: 'مهندس تخطيط',
        actorRole: 'Production Planner',
      );

      final res1 = await repository.getStockReservations('so-test-1');
      expect(res1.length, equals(1));
      expect(res1.first.reservedQuantity, equals(8.0));

      // Order 2 needs 5.0 m3. Since 8.0 is reserved out of 10.0, available is only 2.0 m3 -> Shortage 3.0 m3
      final bom2 = OrderBom(
        id: 'bom-2',
        orderId: 'so-test-2',
        version: 1,
        materialsCost: Money.fromEgp(50000),
        wastePercent: 0.0,
        laborHours: 0.0,
        laborRatePerHour: Money.zero,
        laborCost: Money.zero,
        overheadPercent: 0.0,
        overheadCost: Money.zero,
        totalCost: Money.fromEgp(50000),
        suggestedPrice: Money.fromEgp(70000),
        targetMarginPercent: 20.0,
        isApproved: true,
        createdAt: DateTime.now(),
        items: [
          OrderBomItem(
            id: 'bomi-2',
            orderBomId: 'bom-2',
            materialId: 'mat-beech',
            materialNameAr: 'خشب زان روماني',
            materialNameEn: 'Romanian Beech',
            scalingType: BomScalingType.surfaceArea,
            baseQuantity: 5.0,
            scaledQuantity: 5.0,
            wasteFactorPercent: 0.0,
            finalQuantity: 5.0,
            unit: 'm3',
            unitCost: Money.fromEgp(10000),
            lineCost: Money.fromEgp(50000),
          ),
        ],
      );
      await repository.saveOrderBom(bom2);

      final check2 = await repository.checkMaterialAvailability('so-test-2');
      expect(check2['hasShortage'], isTrue);

      final item2 = (check2['items'] as List).cast<Map<String, dynamic>>().first;
      expect(item2['available_stock'], equals(2.0));
      expect(item2['shortage_quantity'], equals(3.0));

      // Reserving for order 2 reserves the available 2.0 and automatically triggers a pulse alert
      await repository.reserveStockForOrder(
        orderId: 'so-test-2',
        actorName: 'مهندس تخطيط',
        actorRole: 'Production Planner',
      );

      final alerts = await repository.getPulseAlerts(openOnly: true);
      expect(alerts.any((a) => a.relatedOrderId == 'so-test-2' && a.relatedMaterialId == 'mat-beech'), isTrue);

      // Releasing reservations for Order 1 frees the stock
      await repository.releaseStockForOrder(
        orderId: 'so-test-1',
        actorName: 'مدير المصنع',
        actorRole: 'Factory Manager',
      );

      final res1After = await repository.getStockReservations('so-test-1');
      expect(res1After.every((r) => !r.isActive), isTrue);
    });
  });

  group('Purchasing & Goods Receiving Transaction', () {
    test('Purchase Request lifecycle: Draft -> Approved -> Received with weighted average cost update', () async {
      // 1. Create a supplier
      await db.insert(DatabaseTables.tableSuppliers, {
        'id': 'sup-damietta-1',
        'name': 'Damietta Timber',
        'name_ar': 'شركة الأرز للأخشاب دمياط',
        'contact_person': 'الحاج رضوان',
        'phone': '01011112222',
        'address': 'ش المنياوي، دمياط',
        'materials_supplied': 'أخشاب زان وبياض',
        'rating': 4.8,
        'created_at': DateTime.now().toIso8601String(),
      });

      // 2. Create Purchase Request for 10 m3 at 12,000 EGP/m3 (1,200,000 piastres)
      final pr = PurchaseRequest(
        id: 'pr-100',
        prNumber: 'PR-100',
        orderId: 'so-test-1',
        supplierId: 'sup-damietta-1',
        supplierName: 'شركة الأرز للأخشاب دمياط',
        status: PurchaseRequestStatus.pendingApproval,
        items: [
          PurchaseRequestItem(
            id: 'pri-100',
            prId: 'pr-100',
            materialId: 'mat-beech',
            materialNameAr: 'خشب زان روماني',
            materialNameEn: 'Romanian Beech',
            quantityRequested: 10.0,
            quantityReceived: 0.0,
            unit: 'm3',
            estimatedUnitCost: Money.fromEgp(12000),
            totalCost: Money.fromEgp(120000),
          ),
        ],
        totalEstimatedCost: Money.fromEgp(120000),
        notes: 'تغطية عجز طلب صالون ملكي',
        createdBy: 'أمين المخزن',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await repository.createPurchaseRequest(pr);

      // 3. Approve PR with Factory Manager role
      await repository.approvePurchaseRequest(
        prId: pr.id,
        approverName: 'الحاج مجدي',
        approverRole: 'Factory Manager',
        note: 'معتمد للمباشرة في التوريد',
      );

      final approvedPr = await repository.getPurchaseRequestById(pr.id);
      expect(approvedPr, isNotNull);
      expect(approvedPr!.status, equals(PurchaseRequestStatus.approved));

      // 4. Create an open pulse alert linked to mat-beech
      await db.insert(
        DatabaseTables.tablePulseAlerts,
        PulseAlert(
          id: 'alert-shortage-1',
          type: 'material_shortage',
          severity: PulseAlertSeverity.high,
          title: 'عجز خشب زان',
          titleAr: 'عجز خشب زان',
          explanation: 'عجز 2 م3',
          explanationAr: 'عجز 2 م3',
          recommendedAction: 'شراء',
          recommendedActionAr: 'شراء',
          relatedOrderId: 'so-test-1',
          relatedMaterialId: 'mat-beech',
          shortageQuantity: 2.0,
          status: PulseAlertStatus.open,
          createdAt: DateTime.now(),
        ).toMap(),
      );

      // 5. Atomic Goods Receiving Transaction
      // Old stock: 10 m3 @ 10,000 EGP (1,000,000 piastres)
      // New delivery: 10 m3 @ 12,000 EGP (1,200,000 piastres)
      // Expected new stock: 20 m3
      // Expected new weighted average cost:
      // (10 * 10,000 + 10 * 12,000) / 20 = 220,000 / 20 = 11,000 EGP (1,100,000 piastres)
      await repository.receivePurchaseGoods(
        prId: pr.id,
        receivedQuantity: 10.0,
        actorName: 'أمين المخزن',
        actorRole: 'Warehouse Custodian',
      );

      // Verify PR status is received
      final receivedPr = await repository.getPurchaseRequestById(pr.id);
      expect(receivedPr!.status, equals(PurchaseRequestStatus.received));
      expect(receivedPr.items.first.quantityReceived, equals(10.0));

      // Verify material current stock and average cost
      final matRows = await db.query(
        DatabaseTables.tableRawMaterials,
        where: 'id = ?',
        whereArgs: ['mat-beech'],
      );
      final matRow = matRows.first;
      expect(matRow['current_stock'], equals(20.0));
      expect(matRow['average_cost'], equals(1100000)); // Exactly 11,000 EGP in piastres

      // Verify inbound stock move was created
      final stockMoves = await db.query(
        DatabaseTables.tableStockMoves,
        where: 'material_id = ? AND move_type = ?',
        whereArgs: ['mat-beech', StockMoveType.inboundReceipt.name],
      );
      expect(stockMoves.isNotEmpty, isTrue);
      expect(stockMoves.first['quantity'], equals(10.0));
      expect(stockMoves.first['cost_per_unit'], equals(1200000));

      // Verify open shortage alert was automatically resolved!
      final openAlerts = await repository.getPulseAlerts(openOnly: true);
      expect(openAlerts.where((a) => a.relatedMaterialId == 'mat-beech').isEmpty, isTrue);

      final allAlerts = await repository.getPulseAlerts();
      final resolvedAlert = allAlerts.firstWhere((a) => a.id == 'alert-shortage-1');
      expect(resolvedAlert.status, equals(PulseAlertStatus.resolved));

      // Verify audit log has the events
      final auditLogs = await repository.getAuditLogs();
      expect(auditLogs.any((l) => l.action == 'purchase_approved'), isTrue);
      expect(auditLogs.any((l) => l.action == 'goods_received'), isTrue);
    });
  });
}
