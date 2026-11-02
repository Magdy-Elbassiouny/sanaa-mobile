import 'package:flutter/material.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/cost_ledger.dart';
import '../../domain/entities/manufacturing_order.dart';
import '../../domain/entities/money.dart';
import '../../domain/repositories/furniflow_repository.dart';

class CostingProvider extends ChangeNotifier {
  final FurniFlowRepository repository;

  CostingProvider({required this.repository});

  bool _isLoading = false;
  String? _errorMessage;

  List<CostLedger> _costEntries = [];
  ManufacturingOrder? _selectedMo;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<CostLedger> get costEntries => _costEntries;
  ManufacturingOrder? get selectedMo => _selectedMo;

  Money get totalActualCost =>
      _costEntries.fold(Money.zero, (sum, entry) => sum + entry.amount);
  double get totalActualCostEgp => totalActualCost.inEgp;

  Future<void> loadCostingForMo(ManufacturingOrder mo) async {
    _isLoading = true;
    _selectedMo = mo;
    _errorMessage = null;
    notifyListeners();

    try {
      _costEntries = await repository.getCostLedgers(mo.id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> addCostEntry({
    required String moId,
    required CostCategory category,
    required dynamic amount,
    String? description,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final amtMoney = amount is Money
          ? amount
          : Money.fromEgp((amount as num?)?.toDouble() ?? 0.0);

      final entry = CostLedger(
        id: IdGenerator.nextUuid(),
        moId: moId,
        category: category,
        amount: amtMoney,
        description: description,
        timestamp: DateTime.now(),
      );

      await repository.recordCostEntry(entry);
      if (_selectedMo != null) {
        await loadCostingForMo(_selectedMo!);
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
