import 'package:flutter/material.dart';
import '../../domain/entities/ai_insight.dart';
import '../../domain/entities/customer.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/furniflow_repository.dart';

class MoreHubProvider extends ChangeNotifier {
  final FurniFlowRepository repository;

  MoreHubProvider({required this.repository});

  bool _isLoadingCustomers = false;
  List<Customer> _customers = [];
  String? _customersError;

  bool _isLoadingProducts = false;
  List<Product> _products = [];
  String? _productsError;

  bool _isLoadingNotifications = false;
  List<AiInsight> _notifications = [];
  String? _notificationsError;

  bool get isLoadingCustomers => _isLoadingCustomers;
  List<Customer> get customers => _customers;
  String? get customersError => _customersError;

  bool get isLoadingProducts => _isLoadingProducts;
  List<Product> get products => _products;
  String? get productsError => _productsError;

  bool get isLoadingNotifications => _isLoadingNotifications;
  List<AiInsight> get notifications => _notifications;
  String? get notificationsError => _notificationsError;

  int get delayedAlertsCount =>
      _notifications.where((n) => n.type == AiInsightType.deliveryDelayRisk).length;

  int get lowStockAlertsCount =>
      _notifications.where((n) => n.type == AiInsightType.costVarianceWarning).length;

  int get totalAlertsCount => _notifications.length;

  Future<void> loadCustomers() async {
    _isLoadingCustomers = true;
    _customersError = null;
    notifyListeners();

    try {
      _customers = await repository.getCustomers();
    } catch (e) {
      _customersError = e.toString();
    } finally {
      _isLoadingCustomers = false;
      notifyListeners();
    }
  }

  Future<void> loadConfiguratorProducts() async {
    _isLoadingProducts = true;
    _productsError = null;
    notifyListeners();

    try {
      _products = await repository.getProducts();
    } catch (e) {
      _productsError = e.toString();
    } finally {
      _isLoadingProducts = false;
      notifyListeners();
    }
  }

  Future<void> loadNotifications() async {
    _isLoadingNotifications = true;
    _notificationsError = null;
    notifyListeners();

    try {
      _notifications = await repository.getAiInsights();
    } catch (e) {
      _notificationsError = e.toString();
    } finally {
      _isLoadingNotifications = false;
      notifyListeners();
    }
  }
}

