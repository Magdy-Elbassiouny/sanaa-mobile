import 'money.dart';

enum PurchaseRequestStatus {
  draft,
  pendingApproval,
  approved,
  rejected,
  ordered,
  received;

  String localized(bool isArabic) {
    switch (this) {
      case PurchaseRequestStatus.draft:
        return isArabic ? 'مسودة' : 'Draft';
      case PurchaseRequestStatus.pendingApproval:
        return isArabic ? 'بانتظار الاعتماد' : 'Pending Approval';
      case PurchaseRequestStatus.approved:
        return isArabic ? 'معتمد للشراء' : 'Approved';
      case PurchaseRequestStatus.rejected:
        return isArabic ? 'مرفوض' : 'Rejected';
      case PurchaseRequestStatus.ordered:
        return isArabic ? 'تم الطلب من المورد' : 'Ordered';
      case PurchaseRequestStatus.received:
        return isArabic ? 'تم الاستلام بالمخزن' : 'Received';
    }
  }

  static PurchaseRequestStatus fromString(String val) {
    return PurchaseRequestStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => PurchaseRequestStatus.draft,
    );
  }
}

class PurchaseRequestItem {
  final String id;
  final String prId;
  final String materialId;
  final String materialNameAr;
  final String materialNameEn;
  final double quantityRequested;
  final double quantityReceived;
  final String unit;
  final Money estimatedUnitCost;
  final Money totalCost;

  const PurchaseRequestItem({
    required this.id,
    required this.prId,
    required this.materialId,
    required this.materialNameAr,
    required this.materialNameEn,
    required this.quantityRequested,
    this.quantityReceived = 0.0,
    required this.unit,
    required this.estimatedUnitCost,
    required this.totalCost,
  });

  bool get isFullyReceived => quantityReceived >= quantityRequested;
  double get remainingQuantity =>
      quantityRequested > quantityReceived ? quantityRequested - quantityReceived : 0.0;

  String localizedName(bool isArabic) => isArabic ? materialNameAr : materialNameEn;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pr_id': prId,
      'material_id': materialId,
      'material_name_ar': materialNameAr,
      'material_name_en': materialNameEn,
      'quantity_requested': quantityRequested,
      'quantity_received': quantityReceived,
      'unit': unit,
      'estimated_unit_cost': estimatedUnitCost.inPiastres,
      'total_cost': totalCost.inPiastres,
    };
  }

  factory PurchaseRequestItem.fromMap(Map<String, dynamic> map) {
    return PurchaseRequestItem(
      id: map['id'] as String,
      prId: map['pr_id'] as String,
      materialId: map['material_id'] as String,
      materialNameAr: map['material_name_ar'] as String? ?? '',
      materialNameEn: map['material_name_en'] as String? ?? '',
      quantityRequested: (map['quantity_requested'] as num).toDouble(),
      quantityReceived: (map['quantity_received'] as num?)?.toDouble() ?? 0.0,
      unit: map['unit'] as String? ?? '',
      estimatedUnitCost: Money((map['estimated_unit_cost'] as num).toInt()),
      totalCost: Money((map['total_cost'] as num).toInt()),
    );
  }

  PurchaseRequestItem copyWith({
    String? id,
    String? prId,
    String? materialId,
    String? materialNameAr,
    String? materialNameEn,
    double? quantityRequested,
    double? quantityReceived,
    String? unit,
    Money? estimatedUnitCost,
    Money? totalCost,
  }) {
    return PurchaseRequestItem(
      id: id ?? this.id,
      prId: prId ?? this.prId,
      materialId: materialId ?? this.materialId,
      materialNameAr: materialNameAr ?? this.materialNameAr,
      materialNameEn: materialNameEn ?? this.materialNameEn,
      quantityRequested: quantityRequested ?? this.quantityRequested,
      quantityReceived: quantityReceived ?? this.quantityReceived,
      unit: unit ?? this.unit,
      estimatedUnitCost: estimatedUnitCost ?? this.estimatedUnitCost,
      totalCost: totalCost ?? this.totalCost,
    );
  }
}

class PurchaseRequest {
  final String id;
  final String prNumber;
  final String? orderId;
  final String? supplierId;
  final String? supplierName;
  final PurchaseRequestStatus status;
  final List<PurchaseRequestItem> items;
  final Money totalEstimatedCost;
  final String? notes;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PurchaseRequest({
    required this.id,
    required this.prNumber,
    this.orderId,
    this.supplierId,
    this.supplierName,
    required this.status,
    this.items = const [],
    required this.totalEstimatedCost,
    this.notes,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isPendingApproval => status == PurchaseRequestStatus.pendingApproval;
  bool get isApproved => status == PurchaseRequestStatus.approved;
  bool get isOrdered => status == PurchaseRequestStatus.ordered;
  bool get isReceived => status == PurchaseRequestStatus.received;
  bool get isRejected => status == PurchaseRequestStatus.rejected;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pr_number': prNumber,
      'order_id': orderId,
      'supplier_id': supplierId,
      'supplier_name': supplierName,
      'status': status.name,
      'total_estimated_cost': totalEstimatedCost.inPiastres,
      'notes': notes,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory PurchaseRequest.fromMap(
    Map<String, dynamic> map, {
    List<PurchaseRequestItem> items = const [],
  }) {
    return PurchaseRequest(
      id: map['id'] as String,
      prNumber: map['pr_number'] as String,
      orderId: map['order_id'] as String?,
      supplierId: map['supplier_id'] as String?,
      supplierName: map['supplier_name'] as String?,
      status: PurchaseRequestStatus.fromString(map['status'] as String? ?? 'draft'),
      items: items,
      totalEstimatedCost: Money((map['total_estimated_cost'] as num).toInt()),
      notes: map['notes'] as String?,
      createdBy: map['created_by'] as String? ?? 'نظام التخطيط',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  PurchaseRequest copyWith({
    String? id,
    String? prNumber,
    String? orderId,
    String? supplierId,
    String? supplierName,
    PurchaseRequestStatus? status,
    List<PurchaseRequestItem>? items,
    Money? totalEstimatedCost,
    String? notes,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PurchaseRequest(
      id: id ?? this.id,
      prNumber: prNumber ?? this.prNumber,
      orderId: orderId ?? this.orderId,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      status: status ?? this.status,
      items: items ?? this.items,
      totalEstimatedCost: totalEstimatedCost ?? this.totalEstimatedCost,
      notes: notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
