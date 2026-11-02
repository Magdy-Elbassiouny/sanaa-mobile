import 'package:flutter/material.dart';
import '../../core/utils/id_generator.dart';
import '../../domain/entities/audit_log_entry.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/pulse_alert.dart';
import '../../domain/entities/purchase_request.dart';
import '../../domain/entities/supplier.dart';
import '../../domain/repositories/furniflow_repository.dart';

class PurchasingProvider extends ChangeNotifier {
  final FurniFlowRepository repository;

  PurchasingProvider({required this.repository});

  bool _isLoading = false;
  String? _errorMessage;

  List<Supplier> _suppliers = [];
  List<PurchaseRequest> _purchaseRequests = [];
  List<AuditLogEntry> _auditLogs = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Supplier> get suppliers => _suppliers;
  List<PurchaseRequest> get purchaseRequests => _purchaseRequests;
  List<AuditLogEntry> get auditLogs => _auditLogs;

  List<PurchaseRequest> get pendingApprovalRequests =>
      _purchaseRequests.where((pr) => pr.status == PurchaseRequestStatus.pendingApproval).toList();

  Future<void> loadPurchasingData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _suppliers = await repository.getSuppliers();
      _purchaseRequests = await repository.getPurchaseRequests();
      _auditLogs = await repository.getAuditLogs();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createPurchaseRequest(PurchaseRequest pr, {String? alertId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.createPurchaseRequest(pr, alertId: alertId);
      await loadPurchasingData();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Creates a purchase request directly from a shortage pulse alert in 1 tap
  /// Prefills quantity = shortage + safety stock
  /// Prevents duplicate open requests for the same material and order.
  Future<PurchaseRequest?> createFromShortageAlert({
    required PulseAlert alert,
    Supplier? preferredSupplier,
    double safetyStockPercent = 10.0,
    required String createdBy,
  }) async {
    if (alert.relatedMaterialId == null) return null;

    // Check duplicate open PR for same material and order
    final duplicate = _purchaseRequests.any((pr) =>
        pr.orderId == alert.relatedOrderId &&
        pr.status != PurchaseRequestStatus.received &&
        pr.status != PurchaseRequestStatus.rejected &&
        pr.items.any((item) => item.materialId == alert.relatedMaterialId));

    if (duplicate) {
      _errorMessage = 'يوجد بالفعل طلب شراء مفتوح لهذه الخامة لنفس أمر البيع';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_suppliers.isEmpty) {
        _suppliers = await repository.getSuppliers();
      }
      final supplier = preferredSupplier ?? (_suppliers.isNotEmpty ? _suppliers.first : null);

      final shortage = alert.shortageQuantity > 0 ? alert.shortageQuantity : 1.0;
      final requestedQty = shortage * (1.0 + (safetyStockPercent / 100.0));
      final roundedQty = (requestedQty * 10).round() / 10.0;

      // Estimate unit cost
      final materials = await repository.getRawMaterials();
      final mat = materials.firstWhere(
        (m) => m.id == alert.relatedMaterialId,
        orElse: () => materials.first,
      );

      final unitCost = mat.averageCost > Money.zero ? mat.averageCost : Money.fromEgp(100);
      final totalCost = unitCost.multiplyByQuantity(roundedQty);

      final prId = IdGenerator.nextUuid();
      final prNumber = 'PR-${DateTime.now().millisecondsSinceEpoch % 100000}';

      final item = PurchaseRequestItem(
        id: IdGenerator.nextUuid(),
        prId: prId,
        materialId: mat.id,
        materialNameAr: mat.nameAr,
        materialNameEn: mat.nameEn,
        quantityRequested: roundedQty,
        quantityReceived: 0.0,
        unit: mat.unit,
        estimatedUnitCost: unitCost,
        totalCost: totalCost,
      );

      final pr = PurchaseRequest(
        id: prId,
        prNumber: prNumber,
        orderId: alert.relatedOrderId,
        supplierId: supplier?.id,
        supplierName: supplier?.nameAr ?? supplier?.name,
        status: PurchaseRequestStatus.pendingApproval,
        items: [item],
        totalEstimatedCost: totalCost,
        notes: 'تم الإنشاء تلقائياً لتغطية عجز الطلب ${alert.relatedOrderId ?? ""}',
        createdBy: createdBy,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await repository.createPurchaseRequest(pr, alertId: alert.id);
      await loadPurchasingData();
      return pr;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> approveRequest({
    required String prId,
    required String approverName,
    required String approverRole,
    String? note,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.approvePurchaseRequest(
        prId: prId,
        approverName: approverName,
        approverRole: approverRole,
        note: note,
      );
      await loadPurchasingData();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectRequest({
    required String prId,
    required String rejecterName,
    required String rejecterRole,
    String? note,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.rejectPurchaseRequest(
        prId: prId,
        rejecterName: rejecterName,
        rejecterRole: rejecterRole,
        note: note,
      );
      await loadPurchasingData();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> receiveGoods({
    required String prId,
    required double receivedQuantity,
    required String actorName,
    required String actorRole,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.receivePurchaseGoods(
        prId: prId,
        receivedQuantity: receivedQuantity,
        actorName: actorName,
        actorRole: actorRole,
      );
      await loadPurchasingData();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> loadAuditLogs() async {
    try {
      _auditLogs = await repository.getAuditLogs();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
