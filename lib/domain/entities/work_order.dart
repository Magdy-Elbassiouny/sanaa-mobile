enum WorkCenterType {
  carpentry,
  cncMachining,
  prepSanding,
  paintingFinishing,
  upholstery,
  assembly;

  String localized(bool isArabic) {
    switch (this) {
      case WorkCenterType.carpentry:
        return isArabic ? 'النجارة وهيكل الشاسيه' : 'Carpentry & Framing';
      case WorkCenterType.cncMachining:
        return isArabic ? 'التفريغ وماكينات CNC' : 'CNC Machining';
      case WorkCenterType.prepSanding:
        return isArabic ? 'التحضير والصنفرة والقشرة' : 'Prep & Sanding';
      case WorkCenterType.paintingFinishing:
        return isArabic ? 'الدهان والتشطيب' : 'Finishing & Lacquer';
      case WorkCenterType.upholstery:
        return isArabic ? 'التنجيد والأقمشة' : 'Upholstery';
      case WorkCenterType.assembly:
        return isArabic ? 'التجميع النهائي' : 'Final Assembly';
    }
  }

  static WorkCenterType fromString(String val) {
    return WorkCenterType.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => WorkCenterType.carpentry,
    );
  }
}

enum WorkOrderStatus {
  pending,
  inProgress,
  completed,
  reworkRequired;

  String localized(bool isArabic) {
    switch (this) {
      case WorkOrderStatus.pending:
        return isArabic ? 'في الانتظار' : 'Pending';
      case WorkOrderStatus.inProgress:
        return isArabic ? 'جاري التنفيذ' : 'In Progress';
      case WorkOrderStatus.completed:
        return isArabic ? 'منجز' : 'Completed';
      case WorkOrderStatus.reworkRequired:
        return isArabic ? 'إعادة عمل' : 'Rework';
    }
  }

  static WorkOrderStatus fromString(String val) {
    return WorkOrderStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => WorkOrderStatus.pending,
    );
  }
}

class WorkOrder {
  final String id;
  final String moId;
  final int stepNumber;
  final WorkCenterType workCenter;
  final String? assignedArtisan;
  final WorkOrderStatus status;
  final double plannedHours;
  final double actualHours;
  final String? notes;

  const WorkOrder({
    required this.id,
    required this.moId,
    required this.stepNumber,
    required this.workCenter,
    this.assignedArtisan,
    required this.status,
    required this.plannedHours,
    required this.actualHours,
    this.notes,
  });
}
