import 'package:flutter/material.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/repositories/furniflow_repository.dart';

class SalesOrdersProvider extends ChangeNotifier {
  final FurniFlowRepository repository;

  SalesOrdersProvider({required this.repository});

  bool _isLoading = false;
  String? _errorMessage;

  List<SalesOrder> _allOrders = [];
  List<Product> _availableProducts = [];
  List<Customer> _existingCustomers = [];

  String _searchQuery = '';
  OrderStatus? _selectedStatusFilter;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Product> get availableProducts => _availableProducts;
  List<Customer> get existingCustomers => _existingCustomers;
  String get searchQuery => _searchQuery;
  OrderStatus? get selectedStatusFilter => _selectedStatusFilter;

  List<SalesOrder> get filteredOrders {
    return _allOrders.where((order) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          order.orderNumber.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          (order.customer?.name.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ??
              false) ||
          (order.notes?.toLowerCase().contains(_searchQuery.toLowerCase()) ??
              false);

      final matchesStatus =
          _selectedStatusFilter == null ||
          order.status == _selectedStatusFilter;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(OrderStatus? status) {
    _selectedStatusFilter = status;
    notifyListeners();
  }

  Future<void> loadOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allOrders = await repository.getSalesOrders();
      _availableProducts = await repository.getProducts();
      _existingCustomers = await repository.getCustomers();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createOrder({
    required String customerName,
    required String customerPhone,
    required String customerCity,
    required Product product,
    required int quantity,
    required dynamic advancePayment,
    required DateTime promisedDate,
    String? notes,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final customer = Customer(
        id: IdGenerator.nextUuid(),
        name: customerName,
        phone: customerPhone,
        city: customerCity,
        address: '',
        customerType: 'Retail',
        createdAt: DateTime.now(),
      );

      final advanceMoney = advancePayment is Money
          ? advancePayment
          : Money.fromEgp((advancePayment as num?)?.toDouble() ?? 0.0);

      await repository.createSalesOrder(
        customer: customer,
        product: product,
        quantity: quantity,
        advancePayment: advanceMoney,
        promisedDate: promisedDate,
        notes: notes,
      );

      await loadOrders();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateStatus(String orderId, OrderStatus newStatus) async {
    try {
      await repository.updateOrderStatus(orderId, newStatus);
      await loadOrders();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
