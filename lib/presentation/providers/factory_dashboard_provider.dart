import 'package:flutter/material.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/entities/manufacturing_order.dart';
import '../../domain/entities/raw_material.dart';
import '../../domain/repositories/furniflow_repository.dart';

class FactoryDashboardProvider extends ChangeNotifier {
  final FurniFlowRepository repository;

  FactoryDashboardProvider({required this.repository});

  bool _isLoading = true;
  String? _errorMessage;

  int _inProductionCount = 0;
  int _totalOrdersCount = 0;
  int _readyOrdersCount = 0;
  int _deliveredOrdersCount = 0;
  int _activeWorkOrdersCount = 0;
  int _delayedOrdersCount = 0;
  int _lowStockMaterialsCount = 0;

  List<SalesOrder> _recentOrders = [];
  List<ManufacturingOrder> _activeMos = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get inProductionCount => _inProductionCount;
  int get totalOrdersCount => _totalOrdersCount;
  int get readyOrdersCount => _readyOrdersCount;
  int get deliveredOrdersCount => _deliveredOrdersCount;
  int get activeWorkOrdersCount => _activeWorkOrdersCount;

  /// Open orders (not delivered or cancelled) whose promised date has passed.
  int get delayedOrdersCount => _delayedOrdersCount;

  /// Raw materials at or below their reorder threshold.
  int get lowStockMaterialsCount => _lowStockMaterialsCount;

  List<SalesOrder> get recentOrders => _recentOrders;
  List<ManufacturingOrder> get activeMos => _activeMos;

  Future<void> loadDashboardData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final metrics = await repository.getDashboardMetrics();
      _inProductionCount = metrics['inProduction'] as int? ?? 0;
      _totalOrdersCount = metrics['totalOrders'] as int? ?? 0;
      _readyOrdersCount = metrics['readyOrders'] as int? ?? 0;
      _deliveredOrdersCount = metrics['deliveredOrders'] as int? ?? 0;
      _activeWorkOrdersCount = metrics['activeWorkOrders'] as int? ?? 0;

      final allOrders = await repository.getSalesOrders();
      _recentOrders = allOrders.take(6).toList();
      _delayedOrdersCount = _countDelayed(allOrders);

      final materials = await repository.getRawMaterials();
      _lowStockMaterialsCount = _countLowStock(materials);

      _activeMos = await repository.getManufacturingOrders();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  static int _countDelayed(List<SalesOrder> orders) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return orders
        .where(
          (o) =>
              o.status != OrderStatus.delivered &&
              o.status != OrderStatus.cancelled &&
              o.promisedDeliveryDate.isBefore(today),
        )
        .length;
  }

  static int _countLowStock(List<RawMaterial> materials) {
    return materials.where((m) => m.isBelowMinThreshold).length;
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }
}
