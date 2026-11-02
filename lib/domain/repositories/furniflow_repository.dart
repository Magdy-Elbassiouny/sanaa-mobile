import '../entities/ai_insight.dart';
import '../entities/approval.dart';
import '../entities/audit_log_entry.dart';
import '../entities/bom.dart';
import '../entities/chat_message.dart';
import '../entities/cost_ledger.dart';
import '../entities/customer.dart';
import '../entities/manufacturing_order.dart';
import '../entities/money.dart';
import '../entities/order_bom.dart';
import '../entities/order_item_specs.dart';
import '../entities/product.dart';
import '../entities/pulse_alert.dart';
import '../entities/purchase_request.dart';
import '../entities/quality_check.dart';
import '../entities/raw_material.dart';
import '../entities/sales_order.dart';
import '../entities/stock_move.dart';
import '../entities/stock_reservation.dart';
import '../entities/supplier.dart';
import '../entities/work_order.dart';

abstract class FurniFlowRepository {
  // Customers
  Future<List<Customer>> getCustomers();
  Future<Customer?> getCustomerById(String id);
  Future<void> saveCustomer(Customer customer);

  // Products & BOM
  Future<List<Product>> getProducts();
  Future<Product?> getProductById(String id);
  Future<Bom?> getBomForProduct(String productId);

  // Sales Orders
  Future<List<SalesOrder>> getSalesOrders();
  Future<SalesOrder?> getSalesOrderById(String id);
  Future<void> createSalesOrder({
    required Customer customer,
    required Product product,
    required int quantity,
    required Money advancePayment,
    required DateTime promisedDate,
    String? notes,
  });
  Future<void> updateOrderStatus(String orderId, OrderStatus status);

  // Manufacturing Orders & Work Orders
  Future<List<ManufacturingOrder>> getManufacturingOrders();
  Future<ManufacturingOrder?> getManufacturingOrderById(String id);
  Future<List<WorkOrder>> getWorkOrdersForMo(String moId);
  Future<void> updateWorkOrderStatus(
    String workOrderId,
    WorkOrderStatus status,
    double actualHours,
  );
  Future<void> updateMoStatus(String moId, MoStatus status);

  // Raw Materials & Warehouse
  Future<List<RawMaterial>> getRawMaterials();
  Future<void> recordStockMove(StockMove move);
  Future<List<StockMove>> getStockMoves();

  // Quality Control
  Future<List<QualityCheck>> getQualityChecks();
  Future<void> recordQualityCheck(QualityCheck check);

  // Costing Ledger
  Future<List<CostLedger>> getCostLedgers(String moId);
  Future<void> recordCostEntry(CostLedger entry);

  // Dashboard Stats
  Future<Map<String, dynamic>> getDashboardMetrics();

  // AI Insights
  Future<List<AiInsight>> getAiInsights();

  // Chat History
  Future<List<ChatMessage>> getChatHistory();
  Future<void> saveChatMessage(ChatMessage message);
  Future<void> clearChatHistory();

  // Demo Data Reset
  Future<void> resetDemoData();

  // Step 4: Furniture Configurator (Specs)
  Future<OrderItemSpecs?> getOrderItemSpecs(String orderId);
  Future<void> saveOrderItemSpecs(OrderItemSpecs specs);

  // Step 4: Order BOM & Cost Simulator
  Future<List<OrderBom>> getOrderBoms(String orderId);
  Future<OrderBom?> getApprovedOrderBom(String orderId);
  Future<void> saveOrderBom(OrderBom bom);
  Future<void> approveOrderBom({
    required String orderBomId,
    required String approvedBy,
    required String userRole,
    String? note,
  });

  // Step 4: Stock Check & Reservations
  Future<Map<String, dynamic>> checkMaterialAvailability(String orderId);
  Future<void> reserveStockForOrder({
    required String orderId,
    required String actorName,
    required String actorRole,
  });
  Future<void> releaseStockForOrder({
    required String orderId,
    required String actorName,
    required String actorRole,
  });
  Future<List<StockReservation>> getStockReservations(String orderId);
  Future<List<Map<String, dynamic>>> getOrderMaterialsStatus(String orderId);

  // Step 4: Factory Pulse Shortage Alerts
  Future<List<PulseAlert>> getPulseAlerts({bool openOnly = false});
  Future<void> evaluateShortageAlerts();
  Future<void> resolvePulseAlert(String alertId);

  // Step 4: Suppliers & Purchasing
  Future<List<Supplier>> getSuppliers();
  Future<Supplier?> getSupplierById(String id);
  Future<List<PurchaseRequest>> getPurchaseRequests();
  Future<PurchaseRequest?> getPurchaseRequestById(String id);
  Future<void> createPurchaseRequest(PurchaseRequest pr, {String? alertId});
  Future<void> approvePurchaseRequest({
    required String prId,
    required String approverName,
    required String approverRole,
    String? note,
  });
  Future<void> rejectPurchaseRequest({
    required String prId,
    required String rejecterName,
    required String rejecterRole,
    String? note,
  });
  Future<void> receivePurchaseGoods({
    required String prId,
    required double receivedQuantity,
    required String actorName,
    required String actorRole,
  });
  Future<List<Approval>> getApprovalsForEntity(String entityId);

  // Step 4: Audit Log
  Future<List<AuditLogEntry>> getAuditLogs();
  Future<void> recordAuditLog(AuditLogEntry entry);
}
