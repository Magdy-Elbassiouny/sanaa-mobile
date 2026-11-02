import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:furniflow_ai/core/database/database_tables.dart';
import 'package:furniflow_ai/core/database/app_database.dart';
import 'package:furniflow_ai/data/repositories/furniflow_repository_impl.dart';
import 'package:furniflow_ai/domain/entities/bom.dart';
import 'package:furniflow_ai/domain/entities/money.dart';
import 'package:furniflow_ai/domain/entities/order_item_specs.dart';
import 'package:furniflow_ai/domain/entities/purchase_request.dart';
import 'package:furniflow_ai/domain/entities/pulse_alert.dart';
import 'package:furniflow_ai/domain/entities/stock_move.dart';
import 'package:furniflow_ai/domain/services/bom_scaling_calculator.dart';
import 'package:furniflow_ai/presentation/providers/purchasing_provider.dart';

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
  });

  tearDown(() async {
    await db.close();
  });

  test('Full Order Journey: Order -> Specs -> Scaled BOM -> Approval -> Shortage -> Alert -> PR -> Receive -> Stock Covered', () async {
    final now = DateTime.now();

    // 1. Seed Customer, Product, and Raw Material
    await db.insert(DatabaseTables.tableCustomers, {
      'id': 'cust-journey-1',
      'name': 'قصر الدوبارة للموبيليا',
      'phone': '01019998877',
      'city': 'Damietta',
      'address': 'طريق المحور، دمياط',
      'customer_type': 'wholesale',
      'created_at': now.toIso8601String(),
    });

    await db.insert(DatabaseTables.tableProducts, {
      'id': 'prod-journey-1',
      'sku': 'BED-ROYAL-01',
      'name_ar': 'سرير كينج ملكي',
      'name_en': 'Royal King Bed',
      'category': 'Bedrooms',
      'wood_type': 'Beech',
      'dimensions': '180x200x120',
      'base_price': 12000000, // 120,000 EGP in piastres
      'created_at': now.toIso8601String(),
    });

    // Raw Material: Romanian Beech (current stock: 2.0 m3 at 10,000 EGP/m3)
    await db.insert(DatabaseTables.tableRawMaterials, {
      'id': 'mat-beech-1',
      'code': 'RM-BEECH',
      'name_ar': 'خشب زان روماني مستورد',
      'name_en': 'Imported Romanian Beech',
      'category': 'Wood',
      'unit': 'm3',
      'current_stock': 2.0, // Limited stock, will trigger shortage!
      'min_threshold': 4.0,
      'average_cost': 1000000, // 10,000 EGP in piastres
      'updated_at': now.toIso8601String(),
    });

    // Supplier: Damietta Timber Co
    await db.insert(DatabaseTables.tableSuppliers, {
      'id': 'sup-journey-1',
      'name': 'Damietta Timber Import',
      'name_ar': 'شركة أخشاب دمياط الدولية',
      'contact_person': 'م. أحمد رضوان',
      'phone': '01011113333',
      'email': 'ahmed@damietta-timber.eg',
      'address': 'ميناء دمياط، المنطقة الصناعية',
      'materials_supplied': 'أخشاب زان وأرو وبياض',
      'rating': 4.9,
      'created_at': now.toIso8601String(),
    });

    // Base Product BOM: requires 3.0 m3 beech wood for standard 180x200x120
    final baseBom = Bom(
      id: 'base-bom-1',
      productId: 'prod-journey-1',
      version: 'v1.0',
      totalEstimatedCost: const Money(3000000),
      items: [
        BomItem(
          id: 'base-item-1',
          bomId: 'base-bom-1',
          materialNameAr: 'خشب زان روماني مستورد',
          materialNameEn: 'Imported Romanian Beech',
          unit: 'm3',
          standardQuantity: 3.0,
          scrapFactorPercent: 10.0,
          unitCost: Money.fromEgp(10000),
          workCenter: 'Carpentry',
        ),
      ],
      isActive: true,
    );

    // 2. Create Sales Order
    await db.insert(DatabaseTables.tableSalesOrders, {
      'id': 'so-journey-01',
      'order_number': 'SO-JOURNEY-01',
      'customer_id': 'cust-journey-1',
      'total_amount': 16000000,
      'advance_payment': 8000000,
      'remaining_balance': 8000000,
      'status': 'confirmed',
      'order_date': now.toIso8601String(),
      'promised_delivery_date': now.add(const Duration(days: 20)).toIso8601String(),
      'notes': 'طلب غرفة نوم ملكية بمقاسات خاصة',
    });

    // 3. Configure Custom Specs (Length: 220cm, Width: 220cm, Height: 140cm)
    final specs = OrderItemSpecs(
      id: 'specs-journey-1',
      orderId: 'so-journey-01',
      orderItemId: 'item-1',
      productModel: 'BED-ROYAL-01',
      lengthCm: 220.0,
      widthCm: 220.0,
      heightCm: 140.0,
      woodType: 'خشب زان روماني مستورد',
      colorFinish: 'دوكو أبيض مطفي',
      fabric: 'قطيفة تركي ضد البقع',
      accessories: const ['مفصلات هيدروليك بلوم إيطالي'],
      quantity: 1,
      notes: 'أبعاد خاصة لغرفة ماستر',
      createdAt: now,
    );
    await repository.saveOrderItemSpecs(specs);

    final savedSpecs = await repository.getOrderItemSpecs('so-journey-01');
    expect(savedSpecs, isNotNull);
    expect(savedSpecs!.lengthCm, equals(220.0));

    // 4. Generate Scaled Order BOM (v1)
    // Custom dimensions are larger than base (180x200x120), so scaled quantity will be higher
    final orderBom = BomScalingCalculator.scaleBom(
      orderBomId: 'order-bom-v1',
      orderId: 'so-journey-01',
      version: 1,
      baseBom: baseBom,
      baseLength: 180.0,
      baseWidth: 200.0,
      baseHeight: 120.0,
      specs: specs,
      defaultWastePercent: 10.0,
      laborHours: 40.0,
      laborRatePerHour: Money.fromEgp(150),
      overheadPercent: 15.0,
      targetMarginPercent: 25.0,
      isApproved: false,
    );

    expect(orderBom.items.first.scaledQuantity, greaterThan(3.0));
    final requiredQty = orderBom.items.first.finalQuantity; // > 3.5 m3
    expect(requiredQty, greaterThan(3.5));

    // Fix materialId of the scaled item to match our raw material
    final itemWithCorrectMatId = orderBom.items.first.copyWith(
      materialId: 'mat-beech-1',
    );
    final finalOrderBom = orderBom.copyWith(
      items: [itemWithCorrectMatId],
    );

    await repository.saveOrderBom(finalOrderBom);

    // 5. Approve BOM Version 1
    await repository.approveOrderBom(
      orderBomId: finalOrderBom.id,
      approvedBy: 'م. أحمد الشربيني',
      userRole: 'Factory Manager',
      note: 'معتمد للتنفيذ ومطابق لمواصفات العميل',
    );

    final approvedBom = await repository.getApprovedOrderBom('so-journey-01');
    expect(approvedBom, isNotNull);
    expect(approvedBom!.isApproved, isTrue);
    expect(approvedBom.approvedBy, equals('م. أحمد الشربيني'));

    // 6. Check Stock Availability & Reserve Available Stock
    // Available stock is only 2.0 m3, but required is > 3.5 m3 -> Shortage!
    final availability = await repository.checkMaterialAvailability('so-journey-01');
    expect(availability['hasShortage'], isTrue);

    final itemsStatus = (availability['items'] as List).cast<Map<String, dynamic>>();
    expect(itemsStatus.first['material_id'], equals('mat-beech-1'));
    expect(itemsStatus.first['on_hand'], equals(2.0));
    expect(itemsStatus.first['available_stock'], equals(2.0));
    final shortageQty = (itemsStatus.first['shortage_quantity'] as num).toDouble();
    expect(shortageQty, greaterThan(1.5));

    // Reserve available stock (reserves the 2.0 m3)
    await repository.reserveStockForOrder(
      orderId: 'so-journey-01',
      actorName: 'مراقب الإنتاج',
      actorRole: 'Production Planner',
    );

    final reservations = await repository.getStockReservations('so-journey-01');
    expect(reservations.length, equals(1));
    expect(reservations.first.reservedQuantity, equals(2.0));

    // 7. Verify Factory Pulse Shortage Alert was created automatically
    final openAlerts = await repository.getPulseAlerts(openOnly: true);
    final shortageAlert = openAlerts.firstWhere(
      (a) => a.relatedOrderId == 'so-journey-01' && a.relatedMaterialId == 'mat-beech-1',
    );
    expect(shortageAlert.status, equals(PulseAlertStatus.open));
    expect(shortageAlert.shortageQuantity, equals(shortageQty));

    // 8. Create Purchase Request from Alert using PurchasingProvider
    final purchasingProvider = PurchasingProvider(repository: repository);
    await purchasingProvider.loadPurchasingData();

    final pr = await purchasingProvider.createFromShortageAlert(
      alert: shortageAlert,
      safetyStockPercent: 10.0,
      createdBy: 'أمين المخزن',
    );

    expect(pr, isNotNull);
    expect(pr!.status, equals(PurchaseRequestStatus.pendingApproval));
    expect(pr.items.first.materialId, equals('mat-beech-1'));
    expect(pr.items.first.quantityRequested, greaterThan(shortageQty));

    // 9. Manager Approves Purchase Request
    final approveOk = await purchasingProvider.approveRequest(
      prId: pr.id,
      approverName: 'الحاج مجدي',
      approverRole: 'Factory Manager',
      note: 'معتمد للشراء الفوري من مورد دمياط',
    );
    expect(approveOk, isTrue);

    final updatedPr = await repository.getPurchaseRequestById(pr.id);
    expect(updatedPr!.status, equals(PurchaseRequestStatus.approved));

    // 10. Goods Received Transaction (Inbound Delivery from Supplier)
    // Receive requested quantity into warehouse
    final receiveOk = await purchasingProvider.receiveGoods(
      prId: pr.id,
      receivedQuantity: pr.items.first.quantityRequested,
      actorName: 'أمين المخزن',
      actorRole: 'Warehouse Custodian',
    );
    expect(receiveOk, isTrue);

    // Verify inbound stock move
    final stockMoves = await db.query(
      DatabaseTables.tableStockMoves,
      where: 'material_id = ? AND move_type = ?',
      whereArgs: ['mat-beech-1', StockMoveType.inboundReceipt.name],
    );
    expect(stockMoves.isNotEmpty, isTrue);

    // Verify raw material current stock is replenished
    final matRows = await db.query(
      DatabaseTables.tableRawMaterials,
      where: 'id = ?',
      whereArgs: ['mat-beech-1'],
    );
    final newStock = (matRows.first['current_stock'] as num).toDouble();
    expect(newStock, greaterThanOrEqualTo(2.0 + shortageQty));

    // Verify pulse alert has been automatically resolved!
    final openAlertsAfter = await repository.getPulseAlerts(openOnly: true);
    expect(
      openAlertsAfter.where((a) => a.relatedOrderId == 'so-journey-01' && a.relatedMaterialId == 'mat-beech-1').isEmpty,
      isTrue,
    );

    // Verify order material availability is now sufficient!
    final availabilityAfter = await repository.checkMaterialAvailability('so-journey-01');
    expect(availabilityAfter['hasShortage'], isFalse);

    // Verify audit log has complete track record
    final auditLogs = await repository.getAuditLogs();
    expect(auditLogs.any((l) => l.action == 'bom_approval'), isTrue);
    expect(auditLogs.any((l) => l.action == 'purchase_approved'), isTrue);
    expect(auditLogs.any((l) => l.action == 'goods_received'), isTrue);
  });
}
