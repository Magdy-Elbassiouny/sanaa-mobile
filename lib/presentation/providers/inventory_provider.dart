import 'package:flutter/material.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/raw_material.dart';
import '../../domain/entities/stock_move.dart';
import '../../domain/repositories/furniflow_repository.dart';

class InventoryProvider extends ChangeNotifier {
  final FurniFlowRepository repository;

  InventoryProvider({required this.repository});

  bool _isLoading = false;
  String? _errorMessage;

  List<RawMaterial> _materials = [];
  List<StockMove> _stockMoves = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<RawMaterial> get materials => _materials;
  List<StockMove> get stockMoves => _stockMoves;

  Future<void> loadInventory() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _materials = await repository.getRawMaterials();
      _stockMoves = await repository.getStockMoves();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> adjustStock({
    required String materialId,
    required StockMoveType moveType,
    required double quantity,
    required dynamic costPerUnit,
    required String recordedBy,
    String? moId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final costMoney = costPerUnit is Money
          ? costPerUnit
          : Money.fromEgp((costPerUnit as num?)?.toDouble() ?? 0.0);

      final move = StockMove(
        id: IdGenerator.nextUuid(),
        materialId: materialId,
        moId: moId,
        moveType: moveType,
        quantity: quantity,
        costPerUnit: costMoney,
        timestamp: DateTime.now(),
        recordedBy: recordedBy,
      );

      await repository.recordStockMove(move);
      await loadInventory();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
