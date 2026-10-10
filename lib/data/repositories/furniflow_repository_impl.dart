import 'package:sqflite/sqflite.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_tables.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/bom.dart';
import '../../domain/entities/raw_material.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/entities/manufacturing_order.dart';
import '../../domain/entities/work_order.dart';
import '../../domain/entities/stock_move.dart';
import '../../domain/entities/quality_check.dart';
import '../../domain/entities/cost_ledger.dart';
import '../../domain/entities/ai_insight.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/furniflow_repository.dart';

class FurniFlowRepositoryImpl implements FurniFlowRepository {
  final AppDatabase _appDatabase;

  FurniFlowRepositoryImpl({AppDatabase? appDatabase})
    : _appDatabase = appDatabase ?? AppDatabase.instance;

  Future<Database> get _db async => await _appDatabase.database;

  // ---------------------------------------------------------------------------
  // Customers
  // ---------------------------------------------------------------------------
  @override
  Future<List<Customer>> getCustomers() async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableCustomers,
      orderBy: 'created_at DESC',
    );
    return rows.map(_mapRowToCustomer).toList();
  }

  @override
  Future<Customer?> getCustomerById(String id) async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableCustomers,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _mapRowToCustomer(rows.first);
  }

  @override
  Future<void> saveCustomer(Customer customer) async {
    final db = await _db;
    await db.insert(DatabaseTables.tableCustomers, {
      'id': customer.id,
      'name': customer.name,
      'phone': customer.phone,
      'city': customer.city,
      'address': customer.address,
      'customer_type': customer.customerType,
      'created_at': customer.createdAt.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Customer _mapRowToCustomer(Map<String, dynamic> row) {
    return Customer(
      id: row['id'] as String,
      name: row['name'] as String,
      phone: row['phone'] as String,
      city: row['city'] as String,
      address: (row['address'] as String?) ?? '',
      customerType: row['customer_type'] as String,
      createdAt:
          DateTime.tryParse(row['created_at'] as String) ?? DateTime.now(),
    );
  }

  // ---------------------------------------------------------------------------
  // Products & BOM
  // ---------------------------------------------------------------------------
  @override
  Future<List<Product>> getProducts() async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableProducts,
      orderBy: 'created_at ASC',
    );
    return rows.map(_mapRowToProduct).toList();
  }

  @override
  Future<Product?> getProductById(String id) async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableProducts,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _mapRowToProduct(rows.first);
  }

  @override
  Future<Bom?> getBomForProduct(String productId) async {
    final db = await _db;
    final bomRows = await db.query(
      DatabaseTables.tableBoms,
      where: 'product_id = ? AND is_active = 1',
      whereArgs: [productId],
      limit: 1,
    );
    if (bomRows.isEmpty) return null;

    final bomRow = bomRows.first;
    final bomId = bomRow['id'] as String;

    final itemRows = await db.query(
      DatabaseTables.tableBomItems,
      where: 'bom_id = ?',
      whereArgs: [bomId],
    );

    final items = itemRows.map((row) {
      return BomItem(
        id: row['id'] as String,
        bomId: row['bom_id'] as String,
        materialNameAr: row['material_name_ar'] as String,
        materialNameEn: row['material_name_en'] as String,
        unit: row['unit'] as String,
        standardQuantity: (row['standard_quantity'] as num).toDouble(),
        scrapFactorPercent: (row['scrap_factor_percent'] as num).toDouble(),
        unitCost: (row['unit_cost'] as num).toDouble(),
        workCenter: row['work_center'] as String,
      );
    }).toList();

    return Bom(
      id: bomId,
      productId: productId,
      version: bomRow['version'] as String,
      totalEstimatedCost: (bomRow['total_estimated_cost'] as num).toDouble(),
      notes: bomRow['notes'] as String?,
      isActive: (bomRow['is_active'] as int) == 1,
      items: items,
    );
  }

  Product _mapRowToProduct(Map<String, dynamic> row) {
    return Product(
      id: row['id'] as String,
      sku: row['sku'] as String,
      nameAr: row['name_ar'] as String,
      nameEn: row['name_en'] as String,
      category: row['category'] as String,
      woodType: row['wood_type'] as String,
      dimensions: row['dimensions'] as String,
      basePrice: (row['base_price'] as num).toDouble(),
      imageUrl: row['image_url'] as String?,
      createdAt:
          DateTime.tryParse(row['created_at'] as String) ?? DateTime.now(),
    );
  }

  // ---------------------------------------------------------------------------
  // Sales Orders
  // ---------------------------------------------------------------------------
  @override
  Future<List<SalesOrder>> getSalesOrders() async {
    final db = await _db;
    final orderRows = await db.query(
      DatabaseTables.tableSalesOrders,
      orderBy: 'order_date DESC',
    );

    final List<SalesOrder> orders = [];
    for (final row in orderRows) {
      final customer = await getCustomerById(row['customer_id'] as String);
      final items = await _getOrderItemsForOrder(row['id'] as String);

      orders.add(
        SalesOrder(
          id: row['id'] as String,
          orderNumber: row['order_number'] as String,
          customerId: row['customer_id'] as String,
          totalAmount: (row['total_amount'] as num).toDouble(),
          advancePayment: (row['advance_payment'] as num).toDouble(),
          remainingBalance: (row['remaining_balance'] as num).toDouble(),
          status: OrderStatus.fromString(row['status'] as String),
          orderDate:
              DateTime.tryParse(row['order_date'] as String) ?? DateTime.now(),
          promisedDeliveryDate:
              DateTime.tryParse(row['promised_delivery_date'] as String) ??
              DateTime.now(),
          notes: row['notes'] as String?,
          customer: customer,
          items: items,
        ),
      );
    }
    return orders;
  }

  @override
  Future<SalesOrder?> getSalesOrderById(String id) async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableSalesOrders,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final row = rows.first;
    final customer = await getCustomerById(row['customer_id'] as String);
    final items = await _getOrderItemsForOrder(id);

    return SalesOrder(
      id: row['id'] as String,
      orderNumber: row['order_number'] as String,
      customerId: row['customer_id'] as String,
      totalAmount: (row['total_amount'] as num).toDouble(),
      advancePayment: (row['advance_payment'] as num).toDouble(),
      remainingBalance: (row['remaining_balance'] as num).toDouble(),
      status: OrderStatus.fromString(row['status'] as String),
      orderDate:
          DateTime.tryParse(row['order_date'] as String) ?? DateTime.now(),
      promisedDeliveryDate:
          DateTime.tryParse(row['promised_delivery_date'] as String) ??
          DateTime.now(),
      notes: row['notes'] as String?,
      customer: customer,
      items: items,
    );
  }

  Future<List<OrderItem>> _getOrderItemsForOrder(String orderId) async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableOrderItems,
      where: 'order_id = ?',
      whereArgs: [orderId],
    );

    final List<OrderItem> items = [];
    for (final row in rows) {
      final product = await getProductById(row['product_id'] as String);
      items.add(
        OrderItem(
          id: row['id'] as String,
          orderId: row['order_id'] as String,
          productId: row['product_id'] as String,
          quantity: row['quantity'] as int,
          unitPrice: (row['unit_price'] as num).toDouble(),
          customizationNotes: row['customization_notes'] as String?,
          product: product,
        ),
      );
    }
    return items;
  }

  @override
  Future<void> createSalesOrder({
    required Customer customer,
    required Product product,
    required int quantity,
    required double advancePayment,
    required DateTime promisedDate,
    String? notes,
  }) async {
    final db = await _db;

    // Check / Save Customer
    await saveCustomer(customer);

    // Generate Order Number
    final countResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseTables.tableSalesOrders}',
    );
    final totalCount = (countResult.first['count'] as int? ?? 128) + 1;
    final orderId = IdGenerator.nextUuid();
    final orderNumber = IdGenerator.nextOrderNumber(totalCount);
    final totalPrice = product.basePrice * quantity;
    final remaining = (totalPrice - advancePayment).clamp(0.0, double.infinity);
    final nowIso = DateTime.now().toIso8601String();

    await db.transaction((txn) async {
      // 1. Insert Sales Order
      await txn.insert(DatabaseTables.tableSalesOrders, {
        'id': orderId,
        'order_number': orderNumber,
        'customer_id': customer.id,
        'total_amount': totalPrice,
        'advance_payment': advancePayment,
        'remaining_balance': remaining,
        'status': 'inProduction', // New active order scheduled directly
        'order_date': nowIso,
        'promised_delivery_date': promisedDate.toIso8601String(),
        'notes': notes,
      });

      // 2. Insert Order Item
      final itemId = IdGenerator.nextUuid();
      await txn.insert(DatabaseTables.tableOrderItems, {
        'id': itemId,
        'order_id': orderId,
        'product_id': product.id,
        'quantity': quantity,
        'unit_price': product.basePrice,
        'customization_notes': notes,
      });

      // 3. Automatically generate Manufacturing Order (MO) with 6 Shop Floor Work Orders
      final moId = IdGenerator.nextUuid();
      final moNumber = IdGenerator.nextMoNumber(totalCount);
      final estimatedCost = (product.basePrice * 0.55) * quantity;

      await txn.insert(DatabaseTables.tableManufacturingOrders, {
        'id': moId,
        'mo_number': moNumber,
        'sales_order_id': orderId,
        'product_id': product.id,
        'bom_id': 'bom-001',
        'quantity': quantity,
        'status': 'inProgress',
        'start_date': nowIso,
        'target_date': promisedDate.toIso8601String(),
        'estimated_cost': estimatedCost,
        'actual_cost': 0.0,
      });

      // Insert the 6 standard furniture work centers
      final centers = [
        {'center': 'carpentry', 'hours': 32.0, 'step': 1},
        {'center': 'cncMachining', 'hours': 12.0, 'step': 2},
        {'center': 'prepSanding', 'hours': 20.0, 'step': 3},
        {'center': 'paintingFinishing', 'hours': 36.0, 'step': 4},
        {'center': 'upholstery', 'hours': 16.0, 'step': 5},
        {'center': 'assembly', 'hours': 14.0, 'step': 6},
      ];

      for (final c in centers) {
        await txn.insert(DatabaseTables.tableWorkOrders, {
          'id': IdGenerator.nextUuid(),
          'mo_id': moId,
          'step_number': c['step'] as int,
          'work_center': c['center'] as String,
          'assigned_artisan': c['step'] == 1 ? 'أسطى النجارة المعين' : null,
          'status': c['step'] == 1 ? 'inProgress' : 'pending',
          'planned_hours': c['hours'] as double,
          'actual_hours': 0.0,
          'notes': 'أمر تشغيل مرحلي مولد آلياً للطلب $orderNumber',
        });
      }
    });
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final db = await _db;
    await db.update(
      DatabaseTables.tableSalesOrders,
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  // ---------------------------------------------------------------------------
  // Manufacturing & Work Orders
  // ---------------------------------------------------------------------------
  @override
  Future<List<ManufacturingOrder>> getManufacturingOrders() async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableManufacturingOrders,
      orderBy: 'start_date DESC',
    );

    final List<ManufacturingOrder> mos = [];
    for (final row in rows) {
      final product = await getProductById(row['product_id'] as String);
      final workOrders = await getWorkOrdersForMo(row['id'] as String);

      mos.add(
        ManufacturingOrder(
          id: row['id'] as String,
          moNumber: row['mo_number'] as String,
          salesOrderId: row['sales_order_id'] as String,
          productId: row['product_id'] as String,
          bomId: row['bom_id'] as String,
          quantity: row['quantity'] as int,
          status: MoStatus.fromString(row['status'] as String),
          startDate:
              DateTime.tryParse(row['start_date'] as String) ?? DateTime.now(),
          targetDate:
              DateTime.tryParse(row['target_date'] as String) ?? DateTime.now(),
          actualCompletionDate: row['actual_completion_date'] != null
              ? DateTime.tryParse(row['actual_completion_date'] as String)
              : null,
          estimatedCost: (row['estimated_cost'] as num).toDouble(),
          actualCost: (row['actual_cost'] as num).toDouble(),
          product: product,
          workOrders: workOrders,
        ),
      );
    }
    return mos;
  }

  @override
  Future<ManufacturingOrder?> getManufacturingOrderById(String id) async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableManufacturingOrders,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final row = rows.first;
    final product = await getProductById(row['product_id'] as String);
    final workOrders = await getWorkOrdersForMo(id);

    return ManufacturingOrder(
      id: row['id'] as String,
      moNumber: row['mo_number'] as String,
      salesOrderId: row['sales_order_id'] as String,
      productId: row['product_id'] as String,
      bomId: row['bom_id'] as String,
      quantity: row['quantity'] as int,
      status: MoStatus.fromString(row['status'] as String),
      startDate:
          DateTime.tryParse(row['start_date'] as String) ?? DateTime.now(),
      targetDate:
          DateTime.tryParse(row['target_date'] as String) ?? DateTime.now(),
      actualCompletionDate: row['actual_completion_date'] != null
          ? DateTime.tryParse(row['actual_completion_date'] as String)
          : null,
      estimatedCost: (row['estimated_cost'] as num).toDouble(),
      actualCost: (row['actual_cost'] as num).toDouble(),
      product: product,
      workOrders: workOrders,
    );
  }

  @override
  Future<List<WorkOrder>> getWorkOrdersForMo(String moId) async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableWorkOrders,
      where: 'mo_id = ?',
      whereArgs: [moId],
      orderBy: 'step_number ASC',
    );

    return rows.map((row) {
      return WorkOrder(
        id: row['id'] as String,
        moId: row['mo_id'] as String,
        stepNumber: row['step_number'] as int,
        workCenter: WorkCenterType.fromString(row['work_center'] as String),
        assignedArtisan: row['assigned_artisan'] as String?,
        status: WorkOrderStatus.fromString(row['status'] as String),
        plannedHours: (row['planned_hours'] as num).toDouble(),
        actualHours: (row['actual_hours'] as num).toDouble(),
        notes: row['notes'] as String?,
      );
    }).toList();
  }

  @override
  Future<void> updateWorkOrderStatus(
    String workOrderId,
    WorkOrderStatus status,
    double actualHours,
  ) async {
    final db = await _db;
    await db.update(
      DatabaseTables.tableWorkOrders,
      {'status': status.name, 'actual_hours': actualHours},
      where: 'id = ?',
      whereArgs: [workOrderId],
    );
  }

  @override
  Future<void> updateMoStatus(String moId, MoStatus status) async {
    final db = await _db;
    await db.update(
      DatabaseTables.tableManufacturingOrders,
      {
        'status': status.name,
        if (status == MoStatus.completed)
          'actual_completion_date': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [moId],
    );
  }

  // ---------------------------------------------------------------------------
  // Raw Materials & Warehouse
  // ---------------------------------------------------------------------------
  @override
  Future<List<RawMaterial>> getRawMaterials() async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableRawMaterials,
      orderBy: 'code ASC',
    );
    return rows.map((row) {
      return RawMaterial(
        id: row['id'] as String,
        code: row['code'] as String,
        nameAr: row['name_ar'] as String,
        nameEn: row['name_en'] as String,
        category: row['category'] as String,
        unit: row['unit'] as String,
        currentStock: (row['current_stock'] as num).toDouble(),
        minThreshold: (row['min_threshold'] as num).toDouble(),
        averageCost: (row['average_cost'] as num).toDouble(),
        updatedAt:
            DateTime.tryParse(row['updated_at'] as String) ?? DateTime.now(),
      );
    }).toList();
  }

  @override
  Future<void> recordStockMove(StockMove move) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.insert(DatabaseTables.tableStockMoves, {
        'id': move.id,
        'material_id': move.materialId,
        'mo_id': move.moId,
        'move_type': move.moveType.name,
        'quantity': move.quantity,
        'cost_per_unit': move.costPerUnit,
        'timestamp': move.timestamp.toIso8601String(),
        'recorded_by': move.recordedBy,
      });

      // Adjust material stock level
      final delta = move.moveType == StockMoveType.inboundReceipt
          ? move.quantity
          : -move.quantity;

      await txn.rawUpdate(
        'UPDATE ${DatabaseTables.tableRawMaterials} SET current_stock = current_stock + ?, updated_at = ? WHERE id = ?',
        [delta, DateTime.now().toIso8601String(), move.materialId],
      );
    });
  }

  @override
  Future<List<StockMove>> getStockMoves() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT sm.*, rm.name_ar as material_name
      FROM ${DatabaseTables.tableStockMoves} sm
      JOIN ${DatabaseTables.tableRawMaterials} rm ON sm.material_id = rm.id
      ORDER BY sm.timestamp DESC
    ''');

    return rows.map((row) {
      return StockMove(
        id: row['id'] as String,
        materialId: row['material_id'] as String,
        moId: row['mo_id'] as String?,
        moveType: StockMoveType.fromString(row['move_type'] as String),
        quantity: (row['quantity'] as num).toDouble(),
        costPerUnit: (row['cost_per_unit'] as num).toDouble(),
        timestamp:
            DateTime.tryParse(row['timestamp'] as String) ?? DateTime.now(),
        recordedBy: row['recorded_by'] as String,
        materialName: row['material_name'] as String?,
      );
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // Quality Checks
  // ---------------------------------------------------------------------------
  @override
  Future<List<QualityCheck>> getQualityChecks() async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableQualityChecks,
      orderBy: 'timestamp DESC',
    );
    return rows.map((row) {
      return QualityCheck(
        id: row['id'] as String,
        moId: row['mo_id'] as String,
        workOrderId: row['work_order_id'] as String?,
        inspectorName: row['inspector_name'] as String,
        result: QcResult.fromString(row['result'] as String),
        defectCode: row['defect_code'] as String?,
        notes: row['notes'] as String?,
        timestamp:
            DateTime.tryParse(row['timestamp'] as String) ?? DateTime.now(),
      );
    }).toList();
  }

  @override
  Future<void> recordQualityCheck(QualityCheck check) async {
    final db = await _db;
    await db.insert(DatabaseTables.tableQualityChecks, {
      'id': check.id,
      'mo_id': check.moId,
      'work_order_id': check.workOrderId,
      'inspector_name': check.inspectorName,
      'result': check.result.name,
      'defect_code': check.defectCode,
      'notes': check.notes,
      'timestamp': check.timestamp.toIso8601String(),
    });
  }

  // ---------------------------------------------------------------------------
  // Costing Ledgers
  // ---------------------------------------------------------------------------
  @override
  Future<List<CostLedger>> getCostLedgers(String moId) async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableCostLedgers,
      where: 'mo_id = ?',
      whereArgs: [moId],
      orderBy: 'timestamp DESC',
    );

    return rows.map((row) {
      return CostLedger(
        id: row['id'] as String,
        moId: row['mo_id'] as String,
        category: CostCategory.fromString(row['cost_category'] as String),
        amount: (row['amount'] as num).toDouble(),
        description: row['description'] as String?,
        timestamp:
            DateTime.tryParse(row['timestamp'] as String) ?? DateTime.now(),
      );
    }).toList();
  }

  @override
  Future<void> recordCostEntry(CostLedger entry) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.insert(DatabaseTables.tableCostLedgers, {
        'id': entry.id,
        'mo_id': entry.moId,
        'cost_category': entry.category.name,
        'amount': entry.amount,
        'description': entry.description,
        'timestamp': entry.timestamp.toIso8601String(),
      });

      // Update actual cost in Manufacturing Order
      await txn.rawUpdate(
        'UPDATE ${DatabaseTables.tableManufacturingOrders} SET actual_cost = actual_cost + ? WHERE id = ?',
        [entry.amount, entry.moId],
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Dashboard Metrics
  // ---------------------------------------------------------------------------
  @override
  Future<Map<String, dynamic>> getDashboardMetrics() async {
    final db = await _db;

    final totalOrdersResult = await db.rawQuery(
      'SELECT COUNT(*) as total FROM ${DatabaseTables.tableSalesOrders}',
    );
    final inProdResult = await db.rawQuery(
      "SELECT COUNT(*) as in_prod FROM ${DatabaseTables.tableSalesOrders} WHERE status = 'inProduction'",
    );
    final readyResult = await db.rawQuery(
      "SELECT COUNT(*) as ready FROM ${DatabaseTables.tableSalesOrders} WHERE status = 'readyForDelivery'",
    );
    final deliveredResult = await db.rawQuery(
      "SELECT COUNT(*) as delivered FROM ${DatabaseTables.tableSalesOrders} WHERE status = 'delivered'",
    );
    final activeWoResult = await db.rawQuery(
      "SELECT COUNT(*) as active_wo FROM ${DatabaseTables.tableWorkOrders} WHERE status = 'inProgress'",
    );

    final totalOrders = (totalOrdersResult.first['total'] as int?) ?? 128;
    final inProduction = (inProdResult.first['in_prod'] as int?) ?? 34;
    final readyOrders = (readyResult.first['ready'] as int?) ?? 0;
    final deliveredOrders = (deliveredResult.first['delivered'] as int?) ?? 0;
    final activeWorkOrders = (activeWoResult.first['active_wo'] as int?) ?? 0;

    return {
      'totalOrders': totalOrders,
      'inProduction': inProduction,
      'readyOrders': readyOrders,
      'deliveredOrders': deliveredOrders,
      'activeWorkOrders': activeWorkOrders,
    };
  }

  // ---------------------------------------------------------------------------
  // AI Industrial Insights
  // ---------------------------------------------------------------------------
  @override
  Future<List<AiInsight>> getAiInsights() async {
    return [
      AiInsight(
        id: 'ai-ins-01',
        type: AiInsightType.timberNestingWaste,
        titleAr: 'خوارزمية تقطيع الأخشاب (Wood Cut Nesting Optimizer)',
        titleEn: 'Wood Cut Nesting Optimizer',
        descriptionAr:
            'تم رصد إمكانية دمج أوامر تقطيع الشاسيهات لغرف النوم الكلاسيكية لتقليص هدر خشب الزان من 7.2% إلى 4.1%.',
        descriptionEn:
            'Analyzed Beechwood cut pattern across active bedroom batch. Re-nesting reduces wood waste from 7.2% to 4.1%.',
        recommendationAr:
            'تطبيق مخطط القص المقترح على منشار التلسين لدفعة MO-2026-0889 يوفر 0.12 م3 زان روماني.',
        recommendationEn:
            'Apply optimized chop-saw sequence for MO-2026-0889 to save 0.12 m3 Romanian Beechwood.',
        estimatedSavingsEgp: 3420.0,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      AiInsight(
        id: 'ai-ins-02',
        type: AiInsightType.shopFloorBottleneck,
        titleAr: 'تنبيه عنق زجاجة: كبائن الدهان والتشطيب (Paint Bottleneck)',
        titleEn: 'Finishing & Lacquer Booth Bottleneck',
        descriptionAr:
            'تكدس 8 كروت تشغيل في مرحلة دهان الأستر والدوكو بسبب زمن جفاف الرطوبة بالورش.',
        descriptionEn:
            '8 work orders queued at spray booth due to ambient humidity drying times.',
        recommendationAr:
            'تشغيل مجفف الهواء الحراري الإضافي في هنجر دمياط لتسريع دورة الدهان بمقدار 18 ساعة.',
        recommendationEn:
            'Activate secondary forced-air drying chamber in Damietta shop to expedite cure cycle by 18h.',
        estimatedSavingsEgp: 5800.0,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      AiInsight(
        id: 'ai-ins-03',
        type: AiInsightType.costVarianceWarning,
        titleAr: 'مراقبة تكلفة الإسفنج والأقمشة (Upholstery Cost Variance)',
        titleEn: 'Foam & Fabric Variance Watch',
        descriptionAr:
            'استهلاك الإسفنج كثافة 33 تجاوز مقايسة BOM بنسبة 4.8% في صالونات التصدير.',
        descriptionEn:
            'D33 foam consumption exceeded standard BOM by 4.8% on salon production lines.',
        recommendationAr:
            'مراجعة قوالب تقطيع الإسفنج مع أسطى التنجيد لتفادي التجاوز قبل مرحلة الكابوتينيه.',
        recommendationEn:
            'Calibrate foam template dies with head upholsterer before tufting step.',
        estimatedSavingsEgp: 2150.0,
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Chat History Persistence
  // ---------------------------------------------------------------------------
  @override
  Future<List<ChatMessage>> getChatHistory() async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableChatMessages,
      orderBy: 'timestamp ASC',
    );
    return rows.map((r) => ChatMessage.fromMap(r)).toList();
  }

  @override
  Future<void> saveChatMessage(ChatMessage message) async {
    final db = await _db;
    await db.insert(
      DatabaseTables.tableChatMessages,
      message.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> clearChatHistory() async {
    final db = await _db;
    await db.delete(DatabaseTables.tableChatMessages);
  }
}
