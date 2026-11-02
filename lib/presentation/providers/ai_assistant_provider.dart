import 'package:flutter/material.dart';
import '../../domain/entities/ai_insight.dart';
import '../../domain/entities/money.dart';
import '../../domain/repositories/furniflow_repository.dart';

class AiAssistantProvider extends ChangeNotifier {
  final FurniFlowRepository repository;

  AiAssistantProvider({required this.repository});

  bool _isLoading = false;
  String? _errorMessage;

  List<AiInsight> _insights = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<AiInsight> get insights => _insights;

  Money get totalPotentialSavings =>
      _insights.fold(Money.zero, (sum, item) => sum + item.estimatedSavings);

  double get totalPotentialSavingsEgp => totalPotentialSavings.inEgp;

  Future<void> loadInsights() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _insights = await repository.getAiInsights();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
