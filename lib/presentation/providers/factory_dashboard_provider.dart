import 'package:flutter/material.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/entities/manufacturing_order.dart';
import '../../domain/repositories/furniflow_repository.dart';

class FactoryDashboardProvider extends ChangeNotifier {
  final FurniFlowRepository repository;

  FactoryDashboardProvider({required this.repository});

  bool _isLoading = true;
  String? _errorMessage;

  int _inProductionCount = 34;
  int _totalOrdersCount = 128;
  int _readyOrdersCount = 0;
  int _deliveredOrdersCount = 0;
  int _activeWorkOrdersCount = 0;

  List<SalesOrder> _recentOrders = [];
  List<ManufacturingOrder> _activeMos = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get inProductionCount => _inProductionCount;
  int get totalOrdersCount => _totalOrdersCount;
  int get readyOrdersCount => _readyOrdersCount;
  int get deliveredOrdersCount => _deliveredOrdersCount;
  int get activeWorkOrdersCount => _activeWorkOrdersCount;

  List<SalesOrder> get recentOrders => _recentOrders;
  List<ManufacturingOrder> get activeMos => _activeMos;

  Future<void> loadDashboardData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final metrics = await repository.getDashboardMetrics();
      _inProductionCount = metrics['inProduction'] as int? ?? 34;
      _totalOrdersCount = metrics['totalOrders'] as int? ?? 128;
      _readyOrdersCount = metrics['readyOrders'] as int? ?? 0;
      _deliveredOrdersCount = metrics['deliveredOrders'] as int? ?? 0;
      _activeWorkOrdersCount = metrics['activeWorkOrders'] as int? ?? 0;

      final allOrders = await repository.getSalesOrders();
      _recentOrders = allOrders.take(6).toList();

      _activeMos = await repository.getManufacturingOrders();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
