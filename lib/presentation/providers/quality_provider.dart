import 'package:flutter/material.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/quality_check.dart';
import '../../domain/repositories/furniflow_repository.dart';

class QualityProvider extends ChangeNotifier {
  final FurniFlowRepository repository;

  QualityProvider({required this.repository});

  bool _isLoading = false;
  String? _errorMessage;

  List<QualityCheck> _checks = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<QualityCheck> get checks => _checks;

  Future<void> loadQualityChecks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _checks = await repository.getQualityChecks();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> recordCheck({
    required String moId,
    String? workOrderId,
    required String inspectorName,
    required QcResult result,
    String? defectCode,
    String? notes,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final check = QualityCheck(
        id: IdGenerator.nextUuid(),
        moId: moId,
        workOrderId: workOrderId,
        inspectorName: inspectorName,
        result: result,
        defectCode: defectCode,
        notes: notes,
        timestamp: DateTime.now(),
      );

      await repository.recordQualityCheck(check);
      await loadQualityChecks();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
