import 'product.dart';
import 'work_order.dart';

enum MoStatus {
  scheduled,
  inProgress,
  qualityInspection,
  completed,
  delayed;

  String localized(bool isArabic) {
    switch (this) {
      case MoStatus.scheduled:
        return isArabic ? 'مجدول' : 'Scheduled';
      case MoStatus.inProgress:
        return isArabic ? 'جاري التشغيل' : 'In Progress';
      case MoStatus.qualityInspection:
        return isArabic ? 'فحص الجودة' : 'QC Inspection';
      case MoStatus.completed:
        return isArabic ? 'مكتمل' : 'Completed';
      case MoStatus.delayed:
        return isArabic ? 'متأخر' : 'Delayed';
    }
  }

  static MoStatus fromString(String val) {
    return MoStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => MoStatus.scheduled,
    );
  }
}

class ManufacturingOrder {
  final String id;
  final String moNumber;
  final String salesOrderId;
  final String productId;
  final String bomId;
  final int quantity;
  final MoStatus status;
  final DateTime startDate;
  final DateTime targetDate;
  final DateTime? actualCompletionDate;
  final double estimatedCost;
  final double actualCost;
  final Product? product;
  final List<WorkOrder> workOrders;

  const ManufacturingOrder({
    required this.id,
    required this.moNumber,
    required this.salesOrderId,
    required this.productId,
    required this.bomId,
    required this.quantity,
    required this.status,
    required this.startDate,
    required this.targetDate,
    this.actualCompletionDate,
    required this.estimatedCost,
    required this.actualCost,
    this.product,
    this.workOrders = const [],
  });

  double get costVariance => actualCost - estimatedCost;
  double get variancePercentage =>
      estimatedCost > 0 ? (costVariance / estimatedCost) * 100 : 0.0;
}
