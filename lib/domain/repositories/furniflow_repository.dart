import '../entities/customer.dart';
import '../entities/product.dart';
import '../entities/bom.dart';
import '../entities/raw_material.dart';
import '../entities/sales_order.dart';
import '../entities/manufacturing_order.dart';
import '../entities/work_order.dart';
import '../entities/stock_move.dart';
import '../entities/quality_check.dart';
import '../entities/cost_ledger.dart';
import '../entities/ai_insight.dart';
import '../entities/chat_message.dart';
import '../entities/money.dart';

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
}
