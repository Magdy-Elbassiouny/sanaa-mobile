import 'package:flutter/material.dart';
import '../../domain/entities/pulse_alert.dart';
import '../../domain/repositories/furniflow_repository.dart';

class PulseAlertsProvider extends ChangeNotifier {
  final FurniFlowRepository repository;

  PulseAlertsProvider({required this.repository});

  bool _isLoading = false;
  String? _errorMessage;
  List<PulseAlert> _alerts = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<PulseAlert> get alerts => _alerts;
  List<PulseAlert> get openAlerts => _alerts.where((a) => a.isOpen).toList();
  int get openShortageCount => openAlerts.where((a) => a.type == 'material_shortage').length;

  Future<void> loadAlerts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _alerts = await repository.getPulseAlerts();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> evaluateShortages() async {
    try {
      await repository.evaluateShortageAlerts();
      await loadAlerts();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> resolveAlert(String alertId) async {
    try {
      await repository.resolvePulseAlert(alertId);
      await loadAlerts();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
