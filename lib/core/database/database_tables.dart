class DatabaseTables {
  static const String tableCustomers = 'customers';
  static const String tableProducts = 'products';
  static const String tableBoms = 'boms';
  static const String tableBomItems = 'bom_items';
  static const String tableRawMaterials = 'raw_materials';
  static const String tableSalesOrders = 'sales_orders';
  static const String tableOrderItems = 'order_items';
  static const String tableManufacturingOrders = 'manufacturing_orders';
  static const String tableWorkOrders = 'work_orders';
  static const String tableStockMoves = 'stock_moves';
  static const String tableQualityChecks = 'quality_checks';
  static const String tableCostLedgers = 'cost_ledgers';
  static const String tableChatMessages = 'chat_messages';

  // Step 4: Order Journey Tables
  static const String tableOrderItemSpecs = 'order_item_specs';
  static const String tableOrderBoms = 'order_boms';
  static const String tableOrderBomItems = 'order_bom_items';
  static const String tableStockReservations = 'stock_reservations';
  static const String tablePulseAlerts = 'pulse_alerts';
  static const String tableSuppliers = 'suppliers';
  static const String tablePurchaseRequests = 'purchase_requests';
  static const String tablePurchaseRequestItems = 'purchase_request_items';
  static const String tableApprovals = 'approvals';
  static const String tableAuditLog = 'audit_log';

  static const List<String> allTables = [
    tableCustomers,
    tableProducts,
    tableBoms,
    tableBomItems,
    tableRawMaterials,
    tableSalesOrders,
    tableOrderItems,
    tableManufacturingOrders,
    tableWorkOrders,
    tableStockMoves,
    tableQualityChecks,
    tableCostLedgers,
    tableChatMessages,
    tableOrderItemSpecs,
    tableOrderBoms,
    tableOrderBomItems,
    tableStockReservations,
    tablePulseAlerts,
    tableSuppliers,
    tablePurchaseRequests,
    tablePurchaseRequestItems,
    tableApprovals,
    tableAuditLog,
  ];

  static const String createCustomersSql =
      '''
    CREATE TABLE $tableCustomers (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      phone TEXT NOT NULL,
      city TEXT NOT NULL,
      address TEXT,
      customer_type TEXT NOT NULL,
      created_at TEXT NOT NULL
    );
  ''';

  static const String createProductsSql =
      '''
    CREATE TABLE $tableProducts (
      id TEXT PRIMARY KEY,
      sku TEXT UNIQUE NOT NULL,
      name_ar TEXT NOT NULL,
      name_en TEXT NOT NULL,
      category TEXT NOT NULL,
      wood_type TEXT NOT NULL,
      dimensions TEXT NOT NULL,
      base_price INTEGER NOT NULL,
      image_url TEXT,
      created_at TEXT NOT NULL
    );
  ''';

  static const String createBomsSql =
      '''
    CREATE TABLE $tableBoms (
      id TEXT PRIMARY KEY,
      product_id TEXT NOT NULL,
      version TEXT NOT NULL,
      total_estimated_cost INTEGER NOT NULL,
      notes TEXT,
      is_active INTEGER NOT NULL DEFAULT 1,
      FOREIGN KEY (product_id) REFERENCES $tableProducts(id) ON DELETE CASCADE
    );
  ''';

  static const String createBomItemsSql =
      '''
    CREATE TABLE $tableBomItems (
      id TEXT PRIMARY KEY,
      bom_id TEXT NOT NULL,
      material_name_ar TEXT NOT NULL,
      material_name_en TEXT NOT NULL,
      unit TEXT NOT NULL,
      standard_quantity REAL NOT NULL,
      scrap_factor_percent REAL NOT NULL DEFAULT 0.0,
      unit_cost INTEGER NOT NULL,
      work_center TEXT NOT NULL,
      FOREIGN KEY (bom_id) REFERENCES $tableBoms(id) ON DELETE CASCADE
    );
  ''';

  static const String createRawMaterialsSql =
      '''
    CREATE TABLE $tableRawMaterials (
      id TEXT PRIMARY KEY,
      code TEXT UNIQUE NOT NULL,
      name_ar TEXT NOT NULL,
      name_en TEXT NOT NULL,
      category TEXT NOT NULL,
      unit TEXT NOT NULL,
      current_stock REAL NOT NULL DEFAULT 0.0,
      min_threshold REAL NOT NULL DEFAULT 0.0,
      average_cost INTEGER NOT NULL DEFAULT 0,
      updated_at TEXT NOT NULL
    );
  ''';

  static const String createSalesOrdersSql =
      '''
    CREATE TABLE $tableSalesOrders (
      id TEXT PRIMARY KEY,
      order_number TEXT UNIQUE NOT NULL,
      customer_id TEXT NOT NULL,
      total_amount INTEGER NOT NULL,
      advance_payment INTEGER NOT NULL,
      remaining_balance INTEGER NOT NULL,
      status TEXT NOT NULL,
      order_date TEXT NOT NULL,
      promised_delivery_date TEXT NOT NULL,
      notes TEXT,
      FOREIGN KEY (customer_id) REFERENCES $tableCustomers(id)
    );
  ''';

  static const String createOrderItemsSql =
      '''
    CREATE TABLE $tableOrderItems (
      id TEXT PRIMARY KEY,
      order_id TEXT NOT NULL,
      product_id TEXT NOT NULL,
      quantity INTEGER NOT NULL,
      unit_price INTEGER NOT NULL,
      customization_notes TEXT,
      FOREIGN KEY (order_id) REFERENCES $tableSalesOrders(id) ON DELETE CASCADE,
      FOREIGN KEY (product_id) REFERENCES $tableProducts(id)
    );
  ''';

  static const String createManufacturingOrdersSql =
      '''
    CREATE TABLE $tableManufacturingOrders (
      id TEXT PRIMARY KEY,
      mo_number TEXT UNIQUE NOT NULL,
      sales_order_id TEXT NOT NULL,
      product_id TEXT NOT NULL,
      bom_id TEXT NOT NULL,
      quantity INTEGER NOT NULL,
      status TEXT NOT NULL,
      start_date TEXT NOT NULL,
      target_date TEXT NOT NULL,
      actual_completion_date TEXT,
      estimated_cost INTEGER NOT NULL,
      actual_cost INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (sales_order_id) REFERENCES $tableSalesOrders(id),
      FOREIGN KEY (product_id) REFERENCES $tableProducts(id),
      FOREIGN KEY (bom_id) REFERENCES $tableBoms(id)
    );
  ''';

  static const String createWorkOrdersSql =
      '''
    CREATE TABLE $tableWorkOrders (
      id TEXT PRIMARY KEY,
      mo_id TEXT NOT NULL,
      step_number INTEGER NOT NULL,
      work_center TEXT NOT NULL,
      assigned_artisan TEXT,
      status TEXT NOT NULL,
      planned_hours REAL NOT NULL,
      actual_hours REAL NOT NULL DEFAULT 0.0,
      notes TEXT,
      FOREIGN KEY (mo_id) REFERENCES $tableManufacturingOrders(id) ON DELETE CASCADE
    );
  ''';

  static const String createStockMovesSql =
      '''
    CREATE TABLE $tableStockMoves (
      id TEXT PRIMARY KEY,
      material_id TEXT NOT NULL,
      mo_id TEXT,
      move_type TEXT NOT NULL,
      quantity REAL NOT NULL,
      cost_per_unit INTEGER NOT NULL,
      timestamp TEXT NOT NULL,
      recorded_by TEXT NOT NULL,
      FOREIGN KEY (material_id) REFERENCES $tableRawMaterials(id),
      FOREIGN KEY (mo_id) REFERENCES $tableManufacturingOrders(id)
    );
  ''';

  static const String createQualityChecksSql =
      '''
    CREATE TABLE $tableQualityChecks (
      id TEXT PRIMARY KEY,
      mo_id TEXT NOT NULL,
      work_order_id TEXT,
      inspector_name TEXT NOT NULL,
      result TEXT NOT NULL,
      defect_code TEXT,
      notes TEXT,
      timestamp TEXT NOT NULL,
      FOREIGN KEY (mo_id) REFERENCES $tableManufacturingOrders(id),
      FOREIGN KEY (work_order_id) REFERENCES $tableWorkOrders(id)
    );
  ''';

  static const String createCostLedgersSql =
      '''
    CREATE TABLE $tableCostLedgers (
      id TEXT PRIMARY KEY,
      mo_id TEXT NOT NULL,
      cost_category TEXT NOT NULL,
      amount INTEGER NOT NULL,
      description TEXT,
      timestamp TEXT NOT NULL,
      FOREIGN KEY (mo_id) REFERENCES $tableManufacturingOrders(id)
    );
  ''';

  static const String createChatMessagesSql =
      '''
    CREATE TABLE IF NOT EXISTS $tableChatMessages (
      id TEXT PRIMARY KEY,
      text TEXT NOT NULL,
      is_user INTEGER NOT NULL,
      timestamp TEXT NOT NULL,
      metadata_json TEXT
    );
  ''';

  static const String createOrderItemSpecsSql =
      '''
    CREATE TABLE IF NOT EXISTS $tableOrderItemSpecs (
      id TEXT PRIMARY KEY,
      order_id TEXT NOT NULL,
      order_item_id TEXT NOT NULL,
      product_model TEXT NOT NULL,
      length_cm REAL NOT NULL,
      width_cm REAL NOT NULL,
      height_cm REAL NOT NULL,
      wood_type TEXT NOT NULL,
      color_finish TEXT NOT NULL,
      fabric TEXT,
      accessories TEXT,
      quantity INTEGER NOT NULL,
      notes TEXT,
      created_at TEXT NOT NULL
    );
  ''';

  static const String createOrderBomsSql =
      '''
    CREATE TABLE IF NOT EXISTS $tableOrderBoms (
      id TEXT PRIMARY KEY,
      order_id TEXT NOT NULL,
      version INTEGER NOT NULL,
      is_approved INTEGER NOT NULL DEFAULT 0,
      materials_cost INTEGER NOT NULL,
      waste_percent REAL NOT NULL,
      labor_hours REAL NOT NULL,
      labor_rate_per_hour INTEGER NOT NULL,
      labor_cost INTEGER NOT NULL,
      overhead_percent REAL NOT NULL,
      overhead_cost INTEGER NOT NULL,
      total_cost INTEGER NOT NULL,
      target_margin_percent REAL NOT NULL,
      suggested_price INTEGER NOT NULL,
      approved_by TEXT,
      approved_at TEXT,
      created_at TEXT NOT NULL
    );
  ''';

  static const String createOrderBomItemsSql =
      '''
    CREATE TABLE IF NOT EXISTS $tableOrderBomItems (
      id TEXT PRIMARY KEY,
      order_bom_id TEXT NOT NULL,
      material_id TEXT NOT NULL,
      material_name_ar TEXT NOT NULL,
      material_name_en TEXT NOT NULL,
      scaling_type TEXT NOT NULL,
      base_quantity REAL NOT NULL,
      scaled_quantity REAL NOT NULL,
      waste_factor_percent REAL NOT NULL,
      final_quantity REAL NOT NULL,
      unit TEXT NOT NULL,
      unit_cost INTEGER NOT NULL,
      line_cost INTEGER NOT NULL,
      FOREIGN KEY (order_bom_id) REFERENCES $tableOrderBoms(id) ON DELETE CASCADE
    );
  ''';

  static const String createStockReservationsSql =
      '''
    CREATE TABLE IF NOT EXISTS $tableStockReservations (
      id TEXT PRIMARY KEY,
      order_id TEXT NOT NULL,
      material_id TEXT NOT NULL,
      reserved_quantity REAL NOT NULL,
      status TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    );
  ''';

  static const String createPulseAlertsSql =
      '''
    CREATE TABLE IF NOT EXISTS $tablePulseAlerts (
      id TEXT PRIMARY KEY,
      type TEXT NOT NULL,
      severity TEXT NOT NULL,
      title TEXT NOT NULL,
      title_ar TEXT NOT NULL,
      explanation TEXT NOT NULL,
      explanation_ar TEXT NOT NULL,
      recommended_action TEXT NOT NULL,
      recommended_action_ar TEXT NOT NULL,
      related_order_id TEXT,
      related_material_id TEXT,
      shortage_quantity REAL NOT NULL DEFAULT 0.0,
      status TEXT NOT NULL,
      created_at TEXT NOT NULL,
      resolved_at TEXT
    );
  ''';

  static const String createSuppliersSql =
      '''
    CREATE TABLE IF NOT EXISTS $tableSuppliers (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      name_ar TEXT NOT NULL,
      contact_person TEXT NOT NULL,
      phone TEXT NOT NULL,
      email TEXT,
      address TEXT NOT NULL,
      materials_supplied TEXT NOT NULL,
      rating REAL NOT NULL DEFAULT 4.5,
      created_at TEXT NOT NULL
    );
  ''';

  static const String createPurchaseRequestsSql =
      '''
    CREATE TABLE IF NOT EXISTS $tablePurchaseRequests (
      id TEXT PRIMARY KEY,
      pr_number TEXT NOT NULL UNIQUE,
      order_id TEXT,
      supplier_id TEXT,
      supplier_name TEXT,
      status TEXT NOT NULL,
      total_estimated_cost INTEGER NOT NULL,
      notes TEXT,
      created_by TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    );
  ''';

  static const String createPurchaseRequestItemsSql =
      '''
    CREATE TABLE IF NOT EXISTS $tablePurchaseRequestItems (
      id TEXT PRIMARY KEY,
      pr_id TEXT NOT NULL,
      material_id TEXT NOT NULL,
      material_name_ar TEXT NOT NULL,
      material_name_en TEXT NOT NULL,
      quantity_requested REAL NOT NULL,
      quantity_received REAL NOT NULL DEFAULT 0.0,
      unit TEXT NOT NULL,
      estimated_unit_cost INTEGER NOT NULL,
      total_cost INTEGER NOT NULL,
      FOREIGN KEY (pr_id) REFERENCES $tablePurchaseRequests(id) ON DELETE CASCADE
    );
  ''';

  static const String createApprovalsSql =
      '''
    CREATE TABLE IF NOT EXISTS $tableApprovals (
      id TEXT PRIMARY KEY,
      entity_type TEXT NOT NULL,
      entity_id TEXT NOT NULL,
      decision TEXT NOT NULL,
      user_name TEXT NOT NULL,
      user_role TEXT NOT NULL,
      note TEXT,
      created_at TEXT NOT NULL
    );
  ''';

  static const String createAuditLogSql =
      '''
    CREATE TABLE IF NOT EXISTS $tableAuditLog (
      id TEXT PRIMARY KEY,
      action TEXT NOT NULL,
      actor_name TEXT NOT NULL,
      actor_role TEXT NOT NULL,
      entity_type TEXT NOT NULL,
      entity_id TEXT NOT NULL,
      details TEXT NOT NULL,
      timestamp TEXT NOT NULL
    );
  ''';
}
