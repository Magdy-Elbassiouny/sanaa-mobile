import 'package:flutter/material.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/bom.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/order_bom.dart';
import '../../domain/entities/order_item_specs.dart';
import '../../domain/repositories/furniflow_repository.dart';
import '../../domain/services/bom_scaling_calculator.dart';

class BomSimulatorProvider extends ChangeNotifier {
  final FurniFlowRepository repository;

  BomSimulatorProvider({required this.repository});

  bool _isLoading = false;
  String? _errorMessage;
  String? _orderId;

  List<OrderBom> _boms = [];
  OrderBom? _approvedBom;
  OrderBom? _selectedBom;
  OrderItemSpecs? _specs;
  Bom? _baseProductBom;

  // Live simulation interactive parameters
  double _wastePercent = 10.0;
  double _laborHours = 24.0;
  Money _laborRatePerHour = Money.fromEgp(120);
  double _overheadPercent = 12.0;
  double _targetMarginPercent = 25.0;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get orderId => _orderId;
  List<OrderBom> get boms => _boms;
  OrderBom? get approvedBom => _approvedBom;
  OrderBom? get selectedBom => _selectedBom;
  OrderItemSpecs? get specs => _specs;

  double get wastePercent => _wastePercent;
  double get laborHours => _laborHours;
  Money get laborRatePerHour => _laborRatePerHour;
  double get overheadPercent => _overheadPercent;
  double get targetMarginPercent => _targetMarginPercent;

  OrderBom get simulatedBom {
    if (_selectedBom == null) {
      return OrderBom(
        id: 'sim',
        orderId: _orderId ?? '',
        version: 1,
        isApproved: false,
        materialsCost: Money.zero,
        wastePercent: _wastePercent,
        laborHours: _laborHours,
        laborRatePerHour: _laborRatePerHour,
        laborCost: Money.zero,
        overheadPercent: _overheadPercent,
        overheadCost: Money.zero,
        totalCost: Money.zero,
        targetMarginPercent: _targetMarginPercent,
        suggestedPrice: Money.zero,
        createdAt: DateTime.now(),
      );
    }
    return BomScalingCalculator.calculateTotals(
      orderBomId: _selectedBom!.id,
      orderId: _selectedBom!.orderId,
      version: _selectedBom!.version,
      items: _selectedBom!.items,
      wastePercent: _wastePercent,
      laborHours: _laborHours,
      laborRatePerHour: _laborRatePerHour,
      overheadPercent: _overheadPercent,
      targetMarginPercent: _targetMarginPercent,
      isApproved: _selectedBom!.isApproved,
    );
  }

  Money get liveMaterialsCost => simulatedBom.materialsCost;
  Money get liveLaborCost => simulatedBom.laborCost;
  Money get liveOverheadCost => simulatedBom.overheadCost;
  Money get liveTotalCost => simulatedBom.totalCost;
  Money get liveSuggestedPrice => simulatedBom.suggestedPrice;
  Money get liveEstimatedProfit => simulatedBom.estimatedProfit;

  Future<void> loadForOrder(String orderId, {String? productId}) async {
    _isLoading = true;
    _orderId = orderId;
    _errorMessage = null;
    notifyListeners();

    try {
      _specs = await repository.getOrderItemSpecs(orderId);
      _boms = await repository.getOrderBoms(orderId);
      _approvedBom = await repository.getApprovedOrderBom(orderId);

      if (_boms.isNotEmpty) {
        _selectedBom = _approvedBom ?? _boms.first;
        _initSimulationFromBom(_selectedBom!);
      } else {
        await _generateInitialBomFromBase(orderId, productId);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> _generateInitialBomFromBase(String orderId, String? productId) async {
    final products = await repository.getProducts();
    final product = productId != null
        ? products.firstWhere((p) => p.id == productId, orElse: () => products.first)
        : (products.isNotEmpty ? products.first : null);

    if (product != null) {
      _baseProductBom = await repository.getBomForProduct(product.id);
    }

    final specs = _specs ?? OrderItemSpecs(
      id: IdGenerator.nextUuid(),
      orderId: orderId,
      orderItemId: 'item-1',
      productModel: product?.sku ?? 'CUSTOM',
      lengthCm: 180.0,
      widthCm: 90.0,
      heightCm: 85.0,
      woodType: 'خشب زان روماني',
      colorFinish: 'دوكو مطفي',
      fabric: null,
      accessories: const [],
      quantity: 1,
      notes: '',
      createdAt: DateTime.now(),
    );

    final initialBom = _baseProductBom != null
        ? BomScalingCalculator.scaleBom(
            orderBomId: IdGenerator.nextUuid(),
            orderId: orderId,
            version: 1,
            baseBom: _baseProductBom!,
            baseLength: 180.0,
            baseWidth: 90.0,
            baseHeight: 85.0,
            specs: specs,
            defaultWastePercent: _wastePercent,
            laborHours: _laborHours,
            laborRatePerHour: _laborRatePerHour,
            overheadPercent: _overheadPercent,
            targetMarginPercent: _targetMarginPercent,
          )
        : BomScalingCalculator.calculateTotals(
            orderBomId: IdGenerator.nextUuid(),
            orderId: orderId,
            version: 1,
            items: const [],
            wastePercent: _wastePercent,
            laborHours: _laborHours,
            laborRatePerHour: _laborRatePerHour,
            overheadPercent: _overheadPercent,
            targetMarginPercent: _targetMarginPercent,
          );

    await repository.saveOrderBom(initialBom);
    _boms = [initialBom];
    _selectedBom = initialBom;
  }

  void selectVersion(OrderBom bom) {
    _selectedBom = bom;
    _initSimulationFromBom(bom);
    notifyListeners();
  }

  void _initSimulationFromBom(OrderBom bom) {
    _wastePercent = bom.wastePercent;
    _laborHours = bom.laborHours;
    _laborRatePerHour = bom.laborRatePerHour;
    _overheadPercent = bom.overheadPercent;
    _targetMarginPercent = bom.targetMarginPercent;
  }

  void updateWastePercent(double val) {
    _wastePercent = val.clamp(0.0, 50.0);
    notifyListeners();
  }

  void updateLaborHours(double val) {
    _laborHours = val.clamp(1.0, 500.0);
    notifyListeners();
  }

  void updateLaborRate(Money val) {
    _laborRatePerHour = val;
    notifyListeners();
  }

  void updateOverheadPercent(double val) {
    _overheadPercent = val.clamp(0.0, 100.0);
    notifyListeners();
  }

  void updateTargetMarginPercent(double val) {
    _targetMarginPercent = val.clamp(5.0, 80.0);
    notifyListeners();
  }

  Future<bool> saveAsNewVersion() async {
    if (_orderId == null || _selectedBom == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final nextVersion = _boms.isEmpty ? 1 : _boms.map((b) => b.version).reduce((a, b) => a > b ? a : b) + 1;
      final newBomId = IdGenerator.nextUuid();

      final updatedItems = _selectedBom!.items.map((item) {
        final scaledQty = item.scaledQuantity;
        final finalQty = scaledQty * (1 + _wastePercent / 100.0);
        final lineCost = item.unitCost.multiplyByQuantity(finalQty);
        return item.copyWith(
          id: IdGenerator.nextUuid(),
          orderBomId: newBomId,
          wasteFactorPercent: _wastePercent,
          finalQuantity: finalQty,
          lineCost: lineCost,
        );
      }).toList();

      final newBom = OrderBom(
        id: newBomId,
        orderId: _orderId!,
        version: nextVersion,
        isApproved: false,
        items: updatedItems,
        materialsCost: liveMaterialsCost,
        wastePercent: _wastePercent,
        laborHours: _laborHours,
        laborRatePerHour: _laborRatePerHour,
        laborCost: liveLaborCost,
        overheadPercent: _overheadPercent,
        overheadCost: liveOverheadCost,
        totalCost: liveTotalCost,
        targetMarginPercent: _targetMarginPercent,
        suggestedPrice: liveSuggestedPrice,
        createdAt: DateTime.now(),
      );

      await repository.saveOrderBom(newBom);
      _boms = await repository.getOrderBoms(_orderId!);
      _selectedBom = newBom;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> approveVersion({
    required String approverName,
    required String approverRole,
    String? note,
  }) async {
    if (_selectedBom == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.approveOrderBom(
        orderBomId: _selectedBom!.id,
        approvedBy: approverName,
        userRole: approverRole,
        note: note,
      );

      if (_orderId != null) {
        _boms = await repository.getOrderBoms(_orderId!);
        _approvedBom = await repository.getApprovedOrderBom(_orderId!);
        _selectedBom = _approvedBom;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
