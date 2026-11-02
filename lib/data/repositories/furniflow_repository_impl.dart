import 'package:sqflite/sqflite.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_tables.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/ai_insight.dart';
import '../../domain/entities/approval.dart';
import '../../domain/entities/audit_log_entry.dart';
import '../../domain/entities/bom.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/cost_ledger.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/manufacturing_order.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/order_bom.dart';
import '../../domain/entities/order_item_specs.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/pulse_alert.dart';
import '../../domain/entities/purchase_request.dart';
import '../../domain/entities/quality_check.dart';
import '../../domain/entities/raw_material.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/entities/stock_move.dart';
import '../../domain/entities/stock_reservation.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/entities/work_order.dart';
import '../../domain/repositories/furniflow_repository.dart';

class FurniFlowRepositoryImpl implements FurniFlowRepository {
  final AppDatabase _appDatabase;

  FurniFlowRepositoryImpl({AppDatabase? appDatabase})
    : _appDatabase = appDatabase ?? AppDatabase.instance;

  Future<Database> get _db async => await _appDatabase.database;

  Money _moneyFromDb(dynamic value) {
    if (value == null) return Money.zero;
    if (value is int) return Money.fromPiastres(value);
    if (value is num) return Money.fromPiastres(value.round());
    return Money.zero;
  }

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
        unitCost: _moneyFromDb(row['unit_cost']),
        workCenter: row['work_center'] as String,
      );
    }).toList();

    return Bom(
      id: bomId,
      productId: productId,
      version: bomRow['version'] as String,
      totalEstimatedCost: _moneyFromDb(bomRow['total_estimated_cost']),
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
      basePrice: _moneyFromDb(row['base_price']),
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
          totalAmount: _moneyFromDb(row['total_amount']),
          advancePayment: _moneyFromDb(row['advance_payment']),
          remainingBalance: _moneyFromDb(row['remaining_balance']),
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
      totalAmount: _moneyFromDb(row['total_amount']),
      advancePayment: _moneyFromDb(row['advance_payment']),
      remainingBalance: _moneyFromDb(row['remaining_balance']),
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
          unitPrice: _moneyFromDb(row['unit_price']),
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
    required Money advancePayment,
    required DateTime promisedDate,
    String? notes,
  }) async {
    final db = await _db;

    // Generate Order Number
    final countResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseTables.tableSalesOrders}',
    );
    final totalCount = (countResult.first['count'] as int? ?? 0) + 1;
    final orderId = IdGenerator.nextUuid();
    final orderNumber = IdGenerator.nextOrderNumber(totalCount);
    final totalPrice = product.basePrice * quantity;
    final remaining = totalPrice > advancePayment
        ? totalPrice - advancePayment
        : Money.zero;
    final nowIso = DateTime.now().toIso8601String();

    final bom = await getBomForProduct(product.id);
    final bomId = bom?.id ?? 'bom-001';
    final estimatedUnitCost =
        (bom != null && bom.totalEstimatedCost.inPiastres > 0)
            ? bom.totalEstimatedCost
            : product.basePrice.multiplyByPercentage(55);
    final estimatedCost = estimatedUnitCost * quantity;

    await db.transaction((txn) async {
      // 0. Save Customer inside transaction
      await txn.insert(DatabaseTables.tableCustomers, {
        'id': customer.id,
        'name': customer.name,
        'phone': customer.phone,
        'city': customer.city,
        'address': customer.address,
        'customer_type': customer.customerType,
        'created_at': customer.createdAt.toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      // 1. Insert Sales Order
      await txn.insert(DatabaseTables.tableSalesOrders, {
        'id': orderId,
        'order_number': orderNumber,
        'customer_id': customer.id,
        'total_amount': totalPrice.inPiastres,
        'advance_payment': advancePayment.inPiastres,
        'remaining_balance': remaining.inPiastres,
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
        'unit_price': product.basePrice.inPiastres,
        'customization_notes': notes,
      });

      // 3. Automatically generate Manufacturing Order (MO) with 6 Shop Floor Work Orders
      final moId = IdGenerator.nextUuid();
      final moNumber = IdGenerator.nextMoNumber(totalCount);

      await txn.insert(DatabaseTables.tableManufacturingOrders, {
        'id': moId,
        'mo_number': moNumber,
        'sales_order_id': orderId,
        'product_id': product.id,
        'bom_id': bomId,
        'quantity': quantity,
        'status': 'inProgress',
        'start_date': nowIso,
        'target_date': promisedDate.toIso8601String(),
        'estimated_cost': estimatedCost.inPiastres,
        'actual_cost': 0,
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
          estimatedCost: _moneyFromDb(row['estimated_cost']),
          actualCost: _moneyFromDb(row['actual_cost']),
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
      estimatedCost: _moneyFromDb(row['estimated_cost']),
      actualCost: _moneyFromDb(row['actual_cost']),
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
        averageCost: _moneyFromDb(row['average_cost']),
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
        'cost_per_unit': move.costPerUnit.inPiastres,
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
        costPerUnit: _moneyFromDb(row['cost_per_unit']),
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
        amount: _moneyFromDb(row['amount']),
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
        'amount': entry.amount.inPiastres,
        'description': entry.description,
        'timestamp': entry.timestamp.toIso8601String(),
      });

      // Update actual cost in Manufacturing Order
      await txn.rawUpdate(
        'UPDATE ${DatabaseTables.tableManufacturingOrders} SET actual_cost = actual_cost + ? WHERE id = ?',
        [entry.amount.inPiastres, entry.moId],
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

    final totalOrders = (totalOrdersResult.first['total'] as int?) ?? 0;
    final inProduction = (inProdResult.first['in_prod'] as int?) ?? 0;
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
  // AI Industrial Insights (Computed dynamically from real database state)
  // ---------------------------------------------------------------------------
  @override
  Future<List<AiInsight>> getAiInsights() async {
    final db = await _db;
    final List<AiInsight> insights = [];

    // 1. Low stock materials alert
    final lowStockRows = await db.rawQuery(
      'SELECT * FROM ${DatabaseTables.tableRawMaterials} WHERE current_stock <= min_threshold',
    );
    for (final row in lowStockRows) {
      final nameAr = row['name_ar'] as String;
      final nameEn = row['name_en'] as String;
      final current = (row['current_stock'] as num).toDouble();
      final min = (row['min_threshold'] as num).toDouble();
      final unit = row['unit'] as String;
      final shortfall = (min - current).clamp(0.0, double.infinity);
      final avgCost = _moneyFromDb(row['average_cost']);
      final estCost =
          shortfall > 0 ? avgCost.multiplyByQuantity(shortfall) : Money.zero;

      insights.add(
        AiInsight(
          id: 'ins-stock-${row['id']}',
          type: AiInsightType.costVarianceWarning,
          titleAr: 'تنبيه انخفاض رصيد: $nameAr',
          titleEn: 'Low Stock Alert: $nameEn',
          descriptionAr:
              'الرصيد الحالي ($current $unit) أقل من أو يساوي حد الأمان ($min $unit). العجز المقدر: ${shortfall.toStringAsFixed(1)} $unit.',
          descriptionEn:
              'Current stock ($current $unit) is at or below minimum threshold ($min $unit). Estimated shortage: ${shortfall.toStringAsFixed(1)} $unit.',
          recommendationAr:
              'إصدار طلب شراء لتوريد كمية إضافية وتفادي تعطل خطوط التجميع.',
          recommendationEn:
              'Issue procurement requisition to replenish stock and prevent assembly delays.',
          estimatedSavings: estCost,
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      );
    }

    // 2. Delayed orders alert
    final delayedRows = await db.rawQuery(
      "SELECT * FROM ${DatabaseTables.tableSalesOrders} WHERE status NOT IN ('delivered', 'cancelled') AND promised_delivery_date < date('now')",
    );
    for (final row in delayedRows) {
      final orderNum = row['order_number'] as String;
      final total = _moneyFromDb(row['total_amount']);

      insights.add(
        AiInsight(
          id: 'ins-delayed-${row['id']}',
          type: AiInsightType.deliveryDelayRisk,
          titleAr: 'خطر تأخير تسليم: $orderNum',
          titleEn: 'Delivery Delay Risk: $orderNum',
          descriptionAr:
              'تجاوز موعد التسليم المتفق عليه للطلب $orderNum بقيمة إجمالية ${Formatters.currency(total, isArabic: true)}.',
          descriptionEn:
              'Delivery date elapsed for order $orderNum (total: ${Formatters.currency(total, isArabic: false)}).',
          recommendationAr:
              'إعطاء أولوية قصوى لمراحل تشغيل هذا الطلب والتنسيق مع مسؤول التسليم.',
          recommendationEn:
              'Prioritize floor routing for this order and coordinate with dispatch logistics.',
          estimatedSavings: Money.zero,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      );
    }

    // 3. Work order rework alert
    final reworkRows = await db.rawQuery(
      "SELECT wo.*, mo.mo_number FROM ${DatabaseTables.tableWorkOrders} wo JOIN ${DatabaseTables.tableManufacturingOrders} mo ON wo.mo_id = mo.id WHERE wo.status = 'reworkRequired'",
    );
    for (final row in reworkRows) {
      final moNumber = row['mo_number'] as String;
      final center = row['work_center'] as String;

      insights.add(
        AiInsight(
          id: 'ins-rework-${row['id']}',
          type: AiInsightType.shopFloorBottleneck,
          titleAr: 'تنبيه إعادة تشغيل (Rework) في $center',
          titleEn: 'Rework Alert in $center',
          descriptionAr:
              'تم تسجيل إعادة عمل في مرحلة $center لأمر التشغيل $moNumber بناءً على تقرير فحص الجودة.',
          descriptionEn:
              'Rework recorded at $center for MO $moNumber following QC inspection.',
          recommendationAr:
              'مراجعة العيب الفني مع أسطى الورشة واعتماد الإصلاح قبل الترحيل للمرحلة التالية.',
          recommendationEn:
              'Review defect with master artisan and approve correction before stage handover.',
          estimatedSavings: Money.zero,
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
      );
    }

    return insights;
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

  @override
  Future<void> resetDemoData() async {
    await _appDatabase.resetAndSeedDemoData();
  }

  // ---------------------------------------------------------------------------
  // Step 4: Furniture Configurator (Specs)
  // ---------------------------------------------------------------------------
  @override
  Future<OrderItemSpecs?> getOrderItemSpecs(String orderId) async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableOrderItemSpecs,
      where: 'order_id = ?',
      whereArgs: [orderId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return OrderItemSpecs.fromMap(rows.first);
  }

  @override
  Future<void> saveOrderItemSpecs(OrderItemSpecs specs) async {
    final db = await _db;
    await db.insert(
      DatabaseTables.tableOrderItemSpecs,
      specs.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------------------------------------------------------------------------
  // Step 4: Order BOM & Cost Simulator
  // ---------------------------------------------------------------------------
  @override
  Future<List<OrderBom>> getOrderBoms(String orderId) async {
    final db = await _db;
    final bomRows = await db.query(
      DatabaseTables.tableOrderBoms,
      where: 'order_id = ?',
      whereArgs: [orderId],
      orderBy: 'version DESC',
    );

    final List<OrderBom> result = [];
    for (final row in bomRows) {
      final bomId = row['id'] as String;
      final itemRows = await db.query(
        DatabaseTables.tableOrderBomItems,
        where: 'order_bom_id = ?',
        whereArgs: [bomId],
      );
      final items = itemRows.map((r) => OrderBomItem.fromMap(r)).toList();
      result.add(OrderBom.fromMap(row, items: items));
    }
    return result;
  }

  @override
  Future<OrderBom?> getApprovedOrderBom(String orderId) async {
    final db = await _db;
    final bomRows = await db.query(
      DatabaseTables.tableOrderBoms,
      where: 'order_id = ? AND is_approved = 1',
      whereArgs: [orderId],
      limit: 1,
    );
    if (bomRows.isEmpty) return null;

    final bomId = bomRows.first['id'] as String;
    final itemRows = await db.query(
      DatabaseTables.tableOrderBomItems,
      where: 'order_bom_id = ?',
      whereArgs: [bomId],
    );
    final items = itemRows.map((r) => OrderBomItem.fromMap(r)).toList();
    return OrderBom.fromMap(bomRows.first, items: items);
  }

  @override
  Future<void> saveOrderBom(OrderBom bom) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.insert(
        DatabaseTables.tableOrderBoms,
        bom.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.delete(
        DatabaseTables.tableOrderBomItems,
        where: 'order_bom_id = ?',
        whereArgs: [bom.id],
      );
      for (final item in bom.items) {
        await txn.insert(
          DatabaseTables.tableOrderBomItems,
          item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  @override
  Future<void> approveOrderBom({
    required String orderBomId,
    required String approvedBy,
    required String userRole,
    String? note,
  }) async {
    final db = await _db;
    await db.transaction((txn) async {
      final rows = await txn.query(
        DatabaseTables.tableOrderBoms,
        where: 'id = ?',
        whereArgs: [orderBomId],
      );
      if (rows.isEmpty) return;
      final orderId = rows.first['order_id'] as String;
      final totalCost = rows.first['total_cost'] as int;

      await txn.update(
        DatabaseTables.tableOrderBoms,
        {'is_approved': 0},
        where: 'order_id = ?',
        whereArgs: [orderId],
      );

      final now = DateTime.now();
      await txn.update(
        DatabaseTables.tableOrderBoms,
        {
          'is_approved': 1,
          'approved_by': approvedBy,
          'approved_at': now.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [orderBomId],
      );

      await txn.update(
        DatabaseTables.tableManufacturingOrders,
        {'estimated_cost': totalCost},
        where: 'sales_order_id = ?',
        whereArgs: [orderId],
      );

      await txn.insert(
        DatabaseTables.tableApprovals,
        Approval(
          id: IdGenerator.nextUuid(),
          entityType: 'order_bom',
          entityId: orderBomId,
          decision: ApprovalDecision.approved,
          userName: approvedBy,
          userRole: userRole,
          note: note ?? 'تم اعتماد مواصفات وتكلفة تصنيع هذا الإصدار من الـ BOM',
          createdAt: now,
        ).toMap(),
      );

      await txn.insert(
        DatabaseTables.tableAuditLog,
        AuditLogEntry(
          id: IdGenerator.nextUuid(),
          action: 'bom_approval',
          actorName: approvedBy,
          actorRole: userRole,
          entityType: 'order_bom',
          entityId: orderBomId,
          details:
              'اعتماد الإصدار رقم ${rows.first['version']} للطلب $orderId بتكلفة ${totalCost / 100} ج.م',
          timestamp: now,
        ).toMap(),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Step 4: Stock Check & Reservations
  // ---------------------------------------------------------------------------
  @override
  Future<Map<String, dynamic>> checkMaterialAvailability(String orderId) async {
    final bom = await getApprovedOrderBom(orderId);
    if (bom == null || bom.items.isEmpty) {
      return {'hasShortage': false, 'items': <Map<String, dynamic>>[]};
    }

    final db = await _db;
    final List<Map<String, dynamic>> statusList = [];
    bool hasAnyShortage = false;

    for (final item in bom.items) {
      final matRows = await db.query(
        DatabaseTables.tableRawMaterials,
        where: 'id = ?',
        whereArgs: [item.materialId],
      );
      final onHand = matRows.isNotEmpty
          ? (matRows.first['current_stock'] as num).toDouble()
          : 0.0;

      final resRows = await db.rawQuery(
        "SELECT SUM(reserved_quantity) as total_reserved FROM ${DatabaseTables.tableStockReservations} WHERE material_id = ? AND status = 'active' AND order_id != ?",
        [item.materialId, orderId],
      );
      final reservedByOthers =
          resRows.isNotEmpty && resRows.first['total_reserved'] != null
              ? (resRows.first['total_reserved'] as num).toDouble()
              : 0.0;

      final available =
          onHand - reservedByOthers > 0 ? onHand - reservedByOthers : 0.0;
      final requiredQty = item.finalQuantity;
      final shortage = requiredQty > available ? requiredQty - available : 0.0;
      if (shortage > 0) hasAnyShortage = true;

      statusList.add({
        'material_id': item.materialId,
        'material_name': item.materialNameAr,
        'unit': item.unit,
        'required_quantity': requiredQty,
        'available_stock': available,
        'on_hand': onHand,
        'shortage_quantity': shortage,
        'status': shortage == 0
            ? 'available'
            : (available > 0 ? 'partially_available' : 'shortage'),
      });
    }

    return {'hasShortage': hasAnyShortage, 'items': statusList};
  }

  @override
  Future<void> reserveStockForOrder({
    required String orderId,
    required String actorName,
    required String actorRole,
  }) async {
    final db = await _db;
    final availability = await checkMaterialAvailability(orderId);
    final items = (availability['items'] as List<dynamic>?) ?? [];
    if (items.isEmpty) return;

    final now = DateTime.now();

    await db.transaction((txn) async {
      await txn.update(
        DatabaseTables.tableStockReservations,
        {'status': 'released', 'updated_at': now.toIso8601String()},
        where: "order_id = ? AND status = 'active'",
        whereArgs: [orderId],
      );

      for (final item in items) {
        final matId = item['material_id'] as String;
        final requiredQty = (item['required_quantity'] as num).toDouble();
        final available = (item['available_stock'] as num).toDouble();
        final shortage = (item['shortage_quantity'] as num).toDouble();

        final reserveQty = available >= requiredQty ? requiredQty : available;
        if (reserveQty > 0) {
          await txn.insert(
            DatabaseTables.tableStockReservations,
            StockReservation(
              id: IdGenerator.nextUuid(),
              orderId: orderId,
              materialId: matId,
              reservedQuantity: reserveQty,
              status: ReservationStatus.active,
              createdAt: now,
              updatedAt: now,
            ).toMap(),
          );
        }

        if (shortage > 0) {
          final existingAlerts = await txn.query(
            DatabaseTables.tablePulseAlerts,
            where:
                "related_order_id = ? AND related_material_id = ? AND status != 'resolved'",
            whereArgs: [orderId, matId],
          );

          if (existingAlerts.isEmpty) {
            final matName = item['material_name'] as String;
            final unit = item['unit'] as String;
            await txn.insert(
              DatabaseTables.tablePulseAlerts,
              PulseAlert(
                id: IdGenerator.nextUuid(),
                type: 'material_shortage',
                severity: PulseAlertSeverity.high,
                title: 'عجز خامات: $matName',
                titleAr: 'عجز خامات: $matName',
                explanation:
                    'الكمية المطلوبة للطلب $requiredQty $unit ولكن المتاح $available $unit (عجز $shortage $unit)',
                explanationAr:
                    'الكمية المطلوبة للطلب $requiredQty $unit ولكن المتاح $available $unit (عجز $shortage $unit)',
                recommendedAction:
                    'إنشاء طلب شراء فوري لتغطية العجز مع هامش أمان',
                recommendedActionAr:
                    'إنشاء طلب شراء فوري لتغطية العجز مع هامش أمان',
                relatedOrderId: orderId,
                relatedMaterialId: matId,
                shortageQuantity: shortage,
                status: PulseAlertStatus.open,
                createdAt: now,
              ).toMap(),
            );
          }
        }
      }

      await txn.insert(
        DatabaseTables.tableAuditLog,
        AuditLogEntry(
          id: IdGenerator.nextUuid(),
          action: 'stock_reserved',
          actorName: actorName,
          actorRole: actorRole,
          entityType: 'sales_order',
          entityId: orderId,
          details: 'حجز الخامات المتاحة وفحص العجز للطلب $orderId',
          timestamp: now,
        ).toMap(),
      );
    });
  }

  @override
  Future<void> releaseStockForOrder({
    required String orderId,
    required String actorName,
    required String actorRole,
  }) async {
    final db = await _db;
    final now = DateTime.now();
    await db.transaction((txn) async {
      await txn.update(
        DatabaseTables.tableStockReservations,
        {'status': 'released', 'updated_at': now.toIso8601String()},
        where: "order_id = ? AND status = 'active'",
        whereArgs: [orderId],
      );

      await txn.update(
        DatabaseTables.tablePulseAlerts,
        {'status': 'resolved', 'resolved_at': now.toIso8601String()},
        where: "related_order_id = ? AND status != 'resolved'",
        whereArgs: [orderId],
      );

      await txn.insert(
        DatabaseTables.tableAuditLog,
        AuditLogEntry(
          id: IdGenerator.nextUuid(),
          action: 'stock_released',
          actorName: actorName,
          actorRole: actorRole,
          entityType: 'sales_order',
          entityId: orderId,
          details: 'تحرير الخامات المحجوزة للطلب $orderId',
          timestamp: now,
        ).toMap(),
      );
    });
  }

  @override
  Future<List<StockReservation>> getStockReservations(String orderId) async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableStockReservations,
      where: 'order_id = ?',
      whereArgs: [orderId],
      orderBy: 'created_at DESC',
    );
    return rows.map((r) => StockReservation.fromMap(r)).toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getOrderMaterialsStatus(
    String orderId,
  ) async {
    final availability = await checkMaterialAvailability(orderId);
    final items = availability['items'] as List<dynamic>?;
    return items?.cast<Map<String, dynamic>>() ?? [];
  }

  // ---------------------------------------------------------------------------
  // Step 4: Factory Pulse Alerts
  // ---------------------------------------------------------------------------
  @override
  Future<List<PulseAlert>> getPulseAlerts({bool openOnly = false}) async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tablePulseAlerts,
      where: openOnly ? "status != 'resolved'" : null,
      orderBy: 'created_at DESC',
    );
    return rows.map((r) => PulseAlert.fromMap(r)).toList();
  }

  @override
  Future<void> evaluateShortageAlerts() async {
    final db = await _db;
    final orderRows = await db.query(
      DatabaseTables.tableSalesOrders,
      where: "status IN ('confirmed', 'inProduction')",
    );
    for (final row in orderRows) {
      final orderId = row['id'] as String;
      await reserveStockForOrder(
        orderId: orderId,
        actorName: 'نظام مراقبة المصنع',
        actorRole: 'System Automation',
      );
    }
  }

  @override
  Future<void> resolvePulseAlert(String alertId) async {
    final db = await _db;
    await db.update(
      DatabaseTables.tablePulseAlerts,
      {'status': 'resolved', 'resolved_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [alertId],
    );
  }

  // ---------------------------------------------------------------------------
  // Step 4: Suppliers & Purchasing
  // ---------------------------------------------------------------------------
  @override
  Future<List<Supplier>> getSuppliers() async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableSuppliers,
      orderBy: 'rating DESC',
    );
    return rows.map((r) => Supplier.fromMap(r)).toList();
  }

  @override
  Future<Supplier?> getSupplierById(String id) async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableSuppliers,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Supplier.fromMap(rows.first);
  }

  @override
  Future<List<PurchaseRequest>> getPurchaseRequests() async {
    final db = await _db;
    final prRows = await db.query(
      DatabaseTables.tablePurchaseRequests,
      orderBy: 'created_at DESC',
    );

    final List<PurchaseRequest> result = [];
    for (final prRow in prRows) {
      final prId = prRow['id'] as String;
      final itemRows = await db.query(
        DatabaseTables.tablePurchaseRequestItems,
        where: 'pr_id = ?',
        whereArgs: [prId],
      );
      final items =
          itemRows.map((r) => PurchaseRequestItem.fromMap(r)).toList();
      result.add(PurchaseRequest.fromMap(prRow, items: items));
    }
    return result;
  }

  @override
  Future<PurchaseRequest?> getPurchaseRequestById(String id) async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tablePurchaseRequests,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final itemRows = await db.query(
      DatabaseTables.tablePurchaseRequestItems,
      where: 'pr_id = ?',
      whereArgs: [id],
    );
    final items = itemRows.map((r) => PurchaseRequestItem.fromMap(r)).toList();
    return PurchaseRequest.fromMap(rows.first, items: items);
  }

  @override
  Future<void> createPurchaseRequest(
    PurchaseRequest pr, {
    String? alertId,
  }) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.insert(DatabaseTables.tablePurchaseRequests, pr.toMap());
      for (final item in pr.items) {
        await txn.insert(DatabaseTables.tablePurchaseRequestItems, item.toMap());
      }

      if (alertId != null) {
        await txn.update(
          DatabaseTables.tablePulseAlerts,
          {'status': 'acknowledged'},
          where: 'id = ?',
          whereArgs: [alertId],
        );
      }

      await txn.insert(
        DatabaseTables.tableAuditLog,
        AuditLogEntry(
          id: IdGenerator.nextUuid(),
          action: 'purchase_request_created',
          actorName: pr.createdBy,
          actorRole: 'Procurement Specialist',
          entityType: 'purchase_request',
          entityId: pr.id,
          details:
              'إنشاء طلب شراء ${pr.prNumber} بمبلغ ${pr.totalEstimatedCost.format()}',
          timestamp: DateTime.now(),
        ).toMap(),
      );
    });
  }

  @override
  Future<void> approvePurchaseRequest({
    required String prId,
    required String approverName,
    required String approverRole,
    String? note,
  }) async {
    final db = await _db;
    final now = DateTime.now();
    await db.transaction((txn) async {
      await txn.update(
        DatabaseTables.tablePurchaseRequests,
        {
          'status': PurchaseRequestStatus.approved.name,
          'updated_at': now.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [prId],
      );

      await txn.insert(
        DatabaseTables.tableApprovals,
        Approval(
          id: IdGenerator.nextUuid(),
          entityType: 'purchase_request',
          entityId: prId,
          decision: ApprovalDecision.approved,
          userName: approverName,
          userRole: approverRole,
          note: note ?? 'تم اعتماد طلب الشراء من الإدارة',
          createdAt: now,
        ).toMap(),
      );

      await txn.insert(
        DatabaseTables.tableAuditLog,
        AuditLogEntry(
          id: IdGenerator.nextUuid(),
          action: 'purchase_approved',
          actorName: approverName,
          actorRole: approverRole,
          entityType: 'purchase_request',
          entityId: prId,
          details:
              'اعتماد طلب الشراء $prId بواسطة $approverName ($approverRole)',
          timestamp: now,
        ).toMap(),
      );
    });
  }

  @override
  Future<void> rejectPurchaseRequest({
    required String prId,
    required String rejecterName,
    required String rejecterRole,
    String? note,
  }) async {
    final db = await _db;
    final now = DateTime.now();
    await db.transaction((txn) async {
      await txn.update(
        DatabaseTables.tablePurchaseRequests,
        {
          'status': PurchaseRequestStatus.rejected.name,
          'updated_at': now.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [prId],
      );

      await txn.insert(
        DatabaseTables.tableApprovals,
        Approval(
          id: IdGenerator.nextUuid(),
          entityType: 'purchase_request',
          entityId: prId,
          decision: ApprovalDecision.rejected,
          userName: rejecterName,
          userRole: rejecterRole,
          note: note ?? 'تم رفض طلب الشراء',
          createdAt: now,
        ).toMap(),
      );

      await txn.insert(
        DatabaseTables.tableAuditLog,
        AuditLogEntry(
          id: IdGenerator.nextUuid(),
          action: 'purchase_rejected',
          actorName: rejecterName,
          actorRole: rejecterRole,
          entityType: 'purchase_request',
          entityId: prId,
          details: 'رفض طلب الشراء $prId بواسطة $rejecterName ($rejecterRole)',
          timestamp: now,
        ).toMap(),
      );
    });
  }

  @override
  Future<void> receivePurchaseGoods({
    required String prId,
    required double receivedQuantity,
    required String actorName,
    required String actorRole,
  }) async {
    final db = await _db;
    final now = DateTime.now();

    await db.transaction((txn) async {
      final prRows = await txn.query(
        DatabaseTables.tablePurchaseRequests,
        where: 'id = ?',
        whereArgs: [prId],
      );
      if (prRows.isEmpty) return;

      final itemRows = await txn.query(
        DatabaseTables.tablePurchaseRequestItems,
        where: 'pr_id = ?',
        whereArgs: [prId],
      );
      if (itemRows.isEmpty) return;

      for (final item in itemRows) {
        final matId = item['material_id'] as String;
        final unitCost = _moneyFromDb(item['estimated_unit_cost']);
        final qtyToReceive = receivedQuantity > 0
            ? receivedQuantity
            : (item['quantity_requested'] as num).toDouble();

        // A. Inbound Stock Move
        await txn.insert(DatabaseTables.tableStockMoves, {
          'id': IdGenerator.nextUuid(),
          'material_id': matId,
          'mo_id': null,
          'move_type': StockMoveType.inboundReceipt.name,
          'quantity': qtyToReceive,
          'cost_per_unit': unitCost.inPiastres,
          'timestamp': now.toIso8601String(),
          'recorded_by': '$actorName ($actorRole)',
        });

        // B. Update Raw Material Stock and Weighted Average Cost
        final matRows = await txn.query(
          DatabaseTables.tableRawMaterials,
          where: 'id = ?',
          whereArgs: [matId],
        );
        if (matRows.isNotEmpty) {
          final oldStock =
              (matRows.first['current_stock'] as num).toDouble();
          final oldCost = _moneyFromDb(matRows.first['average_cost']);
          final newStock = oldStock + qtyToReceive;

          final newAvgCostPiastres = newStock > 0
              ? (((oldStock * oldCost.inPiastres) +
                          (qtyToReceive * unitCost.inPiastres)) /
                      newStock)
                  .round()
              : unitCost.inPiastres;

          await txn.update(
            DatabaseTables.tableRawMaterials,
            {
              'current_stock': newStock,
              'average_cost': newAvgCostPiastres,
              'updated_at': now.toIso8601String(),
            },
            where: 'id = ?',
            whereArgs: [matId],
          );
        }

        // C. Update PR Item received quantity
        final prevReceived =
            (item['quantity_received'] as num?)?.toDouble() ?? 0.0;
        await txn.update(
          DatabaseTables.tablePurchaseRequestItems,
          {'quantity_received': prevReceived + qtyToReceive},
          where: 'id = ?',
          whereArgs: [item['id']],
        );

        // D. Re-evaluate shortage alerts for this material:
        final openAlerts = await txn.query(
          DatabaseTables.tablePulseAlerts,
          where: "related_material_id = ? AND status != 'resolved'",
          whereArgs: [matId],
        );

        for (final alert in openAlerts) {
          final shortageQty =
              (alert['shortage_quantity'] as num?)?.toDouble() ?? 0.0;
          if (qtyToReceive >= shortageQty) {
            await txn.update(
              DatabaseTables.tablePulseAlerts,
              {
                'status': 'resolved',
                'resolved_at': now.toIso8601String(),
              },
              where: 'id = ?',
              whereArgs: [alert['id']],
            );
          }
        }
      }

      // Mark PR as received
      await txn.update(
        DatabaseTables.tablePurchaseRequests,
        {
          'status': PurchaseRequestStatus.received.name,
          'updated_at': now.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [prId],
      );

      // Record Audit Log
      await txn.insert(
        DatabaseTables.tableAuditLog,
        AuditLogEntry(
          id: IdGenerator.nextUuid(),
          action: 'goods_received',
          actorName: actorName,
          actorRole: actorRole,
          entityType: 'purchase_request',
          entityId: prId,
          details:
              'استلام بضاعة أمر الشراء $prId في المخزن بنجاح وتحديث تكلفة ورصيد الخامات',
          timestamp: now,
        ).toMap(),
      );
    });
  }

  @override
  Future<List<Approval>> getApprovalsForEntity(String entityId) async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableApprovals,
      where: 'entity_id = ?',
      whereArgs: [entityId],
      orderBy: 'created_at DESC',
    );
    return rows.map((r) => Approval.fromMap(r)).toList();
  }

  // ---------------------------------------------------------------------------
  // Step 4: Audit Log
  // ---------------------------------------------------------------------------
  @override
  Future<List<AuditLogEntry>> getAuditLogs() async {
    final db = await _db;
    final rows = await db.query(
      DatabaseTables.tableAuditLog,
      orderBy: 'timestamp DESC',
    );
    return rows.map((r) => AuditLogEntry.fromMap(r)).toList();
  }

  @override
  Future<void> recordAuditLog(AuditLogEntry entry) async {
    final db = await _db;
    await db.insert(DatabaseTables.tableAuditLog, entry.toMap());
  }
}
