import 'package:flutter/material.dart';
import '../../domain/entities/manufacturing_order.dart';
import '../../domain/entities/work_order.dart';
import '../../domain/repositories/furniflow_repository.dart';

class ManufacturingProvider extends ChangeNotifier {
  final FurniFlowRepository repository;

  ManufacturingProvider({required this.repository});

  bool _isLoading = false;
  String? _errorMessage;

  List<ManufacturingOrder> _manufacturingOrders = [];
  ManufacturingOrder? _selectedMo;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ManufacturingOrder> get manufacturingOrders => _manufacturingOrders;
  ManufacturingOrder? get selectedMo => _selectedMo;

  Future<void> loadManufacturingOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _manufacturingOrders = await repository.getManufacturingOrders();
      if (_manufacturingOrders.isNotEmpty && _selectedMo == null) {
        _selectedMo = _manufacturingOrders.first;
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void selectMo(ManufacturingOrder mo) {
    _selectedMo = mo;
    notifyListeners();
  }

  Future<void> advanceWorkOrder(
    String workOrderId,
    WorkOrderStatus newStatus,
    double actualHours,
  ) async {
    try {
      await repository.updateWorkOrderStatus(
        workOrderId,
        newStatus,
        actualHours,
      );
      await loadManufacturingOrders();
      if (_selectedMo != null) {
        _selectedMo = await repository.getManufacturingOrderById(
          _selectedMo!.id,
        );
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateMoStatus(String moId, MoStatus status) async {
    try {
      await repository.updateMoStatus(moId, status);
      await loadManufacturingOrders();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
