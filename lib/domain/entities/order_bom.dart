import 'money.dart';

/// Scaling category used to dimensionally scale base BOM materials to custom orders.
enum BomScalingType {
  surfaceArea, // Timber, MDF, veneer, lacquer/paints
  fabric, // Upholstery velvet, leather, foams
  fixed; // Hardware, handles, slides, brackets

  String localized(bool isArabic) {
    switch (this) {
      case BomScalingType.surfaceArea:
        return isArabic ? 'مساحة السطح (أخشاب ودهانات)' : 'Surface Area (Wood & Finishes)';
      case BomScalingType.fabric:
        return isArabic ? 'مساحة التنجيد (أقمشة وإسفنج)' : 'Upholstered Area (Fabric & Foam)';
      case BomScalingType.fixed:
        return isArabic ? 'ثابت بالقطعة (إكسسوارات)' : 'Fixed per unit (Hardware)';
    }
  }

  static BomScalingType fromString(String val) {
    return BomScalingType.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => BomScalingType.surfaceArea,
    );
  }
}

/// An individual material line item within an order-specific scaled BOM.
class OrderBomItem {
  final String id;
  final String orderBomId;
  final String materialId;
  final String materialNameAr;
  final String materialNameEn;
  final BomScalingType scalingType;
  final double baseQuantity;
  final double scaledQuantity;
  final double wasteFactorPercent;
  final double finalQuantity;
  final String unit;
  final Money unitCost;
  final Money lineCost;

  const OrderBomItem({
    required this.id,
    required this.orderBomId,
    required this.materialId,
    required this.materialNameAr,
    required this.materialNameEn,
    required this.scalingType,
    required this.baseQuantity,
    required this.scaledQuantity,
    required this.wasteFactorPercent,
    required this.finalQuantity,
    required this.unit,
    required this.unitCost,
    required this.lineCost,
  });

  String localizedName(bool isArabic) => isArabic ? materialNameAr : materialNameEn;

  OrderBomItem copyWith({
    String? id,
    String? orderBomId,
    String? materialId,
    String? materialNameAr,
    String? materialNameEn,
    BomScalingType? scalingType,
    double? baseQuantity,
    double? scaledQuantity,
    double? wasteFactorPercent,
    double? finalQuantity,
    String? unit,
    Money? unitCost,
    Money? lineCost,
  }) {
    return OrderBomItem(
      id: id ?? this.id,
      orderBomId: orderBomId ?? this.orderBomId,
      materialId: materialId ?? this.materialId,
      materialNameAr: materialNameAr ?? this.materialNameAr,
      materialNameEn: materialNameEn ?? this.materialNameEn,
      scalingType: scalingType ?? this.scalingType,
      baseQuantity: baseQuantity ?? this.baseQuantity,
      scaledQuantity: scaledQuantity ?? this.scaledQuantity,
      wasteFactorPercent: wasteFactorPercent ?? this.wasteFactorPercent,
      finalQuantity: finalQuantity ?? this.finalQuantity,
      unit: unit ?? this.unit,
      unitCost: unitCost ?? this.unitCost,
      lineCost: lineCost ?? this.lineCost,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_bom_id': orderBomId,
      'material_id': materialId,
      'material_name_ar': materialNameAr,
      'material_name_en': materialNameEn,
      'scaling_type': scalingType.name,
      'base_quantity': baseQuantity,
      'scaled_quantity': scaledQuantity,
      'waste_factor_percent': wasteFactorPercent,
      'final_quantity': finalQuantity,
      'unit': unit,
      'unit_cost': unitCost.inPiastres,
      'line_cost': lineCost.inPiastres,
    };
  }

  factory OrderBomItem.fromMap(Map<String, dynamic> map) {
    return OrderBomItem(
      id: map['id'] as String,
      orderBomId: map['order_bom_id'] as String,
      materialId: map['material_id'] as String,
      materialNameAr: map['material_name_ar'] as String? ?? '',
      materialNameEn: map['material_name_en'] as String? ?? '',
      scalingType: BomScalingType.fromString(map['scaling_type'] as String? ?? 'surfaceArea'),
      baseQuantity: (map['base_quantity'] as num).toDouble(),
      scaledQuantity: (map['scaled_quantity'] as num).toDouble(),
      wasteFactorPercent: (map['waste_factor_percent'] as num).toDouble(),
      finalQuantity: (map['final_quantity'] as num).toDouble(),
      unit: map['unit'] as String,
      unitCost: Money((map['unit_cost'] as num).toInt()),
      lineCost: Money((map['line_cost'] as num).toInt()),
    );
  }
}

/// Order-specific Bill of Materials with versioning, cost simulation, and approval lock.
class OrderBom {
  final String id;
  final String orderId;
  final int version;
  final bool isApproved;
  final List<OrderBomItem> items;
  final Money materialsCost;
  final double wastePercent;
  final double laborHours;
  final Money laborRatePerHour;
  final Money laborCost;
  final double overheadPercent;
  final Money overheadCost;
  final Money totalCost;
  final double targetMarginPercent;
  final Money suggestedPrice;
  final String? approvedBy;
  final DateTime? approvedAt;
  final DateTime createdAt;

  const OrderBom({
    required this.id,
    required this.orderId,
    required this.version,
    required this.isApproved,
    this.items = const [],
    required this.materialsCost,
    required this.wastePercent,
    required this.laborHours,
    required this.laborRatePerHour,
    required this.laborCost,
    required this.overheadPercent,
    required this.overheadCost,
    required this.totalCost,
    required this.targetMarginPercent,
    required this.suggestedPrice,
    this.approvedBy,
    this.approvedAt,
    required this.createdAt,
  });

  /// True if this version has been approved and cannot be altered.
  bool get isLocked => isApproved;

  /// Effective estimated profit = suggestedPrice - totalCost
  Money get estimatedProfit => suggestedPrice > totalCost ? suggestedPrice - totalCost : Money.zero;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'version': version,
      'is_approved': isApproved ? 1 : 0,
      'materials_cost': materialsCost.inPiastres,
      'waste_percent': wastePercent,
      'labor_hours': laborHours,
      'labor_rate_per_hour': laborRatePerHour.inPiastres,
      'labor_cost': laborCost.inPiastres,
      'overhead_percent': overheadPercent,
      'overhead_cost': overheadCost.inPiastres,
      'total_cost': totalCost.inPiastres,
      'target_margin_percent': targetMarginPercent,
      'suggested_price': suggestedPrice.inPiastres,
      'approved_by': approvedBy,
      'approved_at': approvedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory OrderBom.fromMap(Map<String, dynamic> map, {List<OrderBomItem> items = const []}) {
    return OrderBom(
      id: map['id'] as String,
      orderId: map['order_id'] as String,
      version: (map['version'] as num).toInt(),
      isApproved: (map['is_approved'] as int? ?? 0) == 1,
      items: items,
      materialsCost: Money((map['materials_cost'] as num).toInt()),
      wastePercent: (map['waste_percent'] as num).toDouble(),
      laborHours: (map['labor_hours'] as num).toDouble(),
      laborRatePerHour: Money((map['labor_rate_per_hour'] as num).toInt()),
      laborCost: Money((map['labor_cost'] as num).toInt()),
      overheadPercent: (map['overhead_percent'] as num).toDouble(),
      overheadCost: Money((map['overhead_cost'] as num).toInt()),
      totalCost: Money((map['total_cost'] as num).toInt()),
      targetMarginPercent: (map['target_margin_percent'] as num).toDouble(),
      suggestedPrice: Money((map['suggested_price'] as num).toInt()),
      approvedBy: map['approved_by'] as String?,
      approvedAt: map['approved_at'] != null ? DateTime.parse(map['approved_at'] as String) : null,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  OrderBom copyWith({
    String? id,
    String? orderId,
    int? version,
    bool? isApproved,
    List<OrderBomItem>? items,
    Money? materialsCost,
    double? wastePercent,
    double? laborHours,
    Money? laborRatePerHour,
    Money? laborCost,
    double? overheadPercent,
    Money? overheadCost,
    Money? totalCost,
    double? targetMarginPercent,
    Money? suggestedPrice,
    String? approvedBy,
    DateTime? approvedAt,
    DateTime? createdAt,
  }) {
    return OrderBom(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      version: version ?? this.version,
      isApproved: isApproved ?? this.isApproved,
      items: items ?? this.items,
      materialsCost: materialsCost ?? this.materialsCost,
      wastePercent: wastePercent ?? this.wastePercent,
      laborHours: laborHours ?? this.laborHours,
      laborRatePerHour: laborRatePerHour ?? this.laborRatePerHour,
      laborCost: laborCost ?? this.laborCost,
      overheadPercent: overheadPercent ?? this.overheadPercent,
      overheadCost: overheadCost ?? this.overheadCost,
      totalCost: totalCost ?? this.totalCost,
      targetMarginPercent: targetMarginPercent ?? this.targetMarginPercent,
      suggestedPrice: suggestedPrice ?? this.suggestedPrice,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
