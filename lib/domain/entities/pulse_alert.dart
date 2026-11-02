enum PulseAlertSeverity {
  low,
  medium,
  high,
  critical;

  String localized(bool isArabic) {
    switch (this) {
      case PulseAlertSeverity.low:
        return isArabic ? 'منخفض' : 'Low';
      case PulseAlertSeverity.medium:
        return isArabic ? 'متوسط' : 'Medium';
      case PulseAlertSeverity.high:
        return isArabic ? 'مرتفع' : 'High';
      case PulseAlertSeverity.critical:
        return isArabic ? 'حرج' : 'Critical';
    }
  }

  static PulseAlertSeverity fromString(String val) {
    return PulseAlertSeverity.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => PulseAlertSeverity.medium,
    );
  }
}

enum PulseAlertStatus {
  open,
  acknowledged,
  resolved;

  String localized(bool isArabic) {
    switch (this) {
      case PulseAlertStatus.open:
        return isArabic ? 'نشط' : 'Open';
      case PulseAlertStatus.acknowledged:
        return isArabic ? 'تم الاطلاع' : 'Acknowledged';
      case PulseAlertStatus.resolved:
        return isArabic ? 'تم الحل' : 'Resolved';
    }
  }

  static PulseAlertStatus fromString(String val) {
    return PulseAlertStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => PulseAlertStatus.open,
    );
  }
}

/// Factory Pulse industrial alert for shortages, bottlenecks, and delivery risks.
class PulseAlert {
  final String id;
  final String type; // 'material_shortage', 'delivery_delay', 'quality_issue'
  final PulseAlertSeverity severity;
  final String title;
  final String titleAr;
  final String explanation;
  final String explanationAr;
  final String recommendedAction;
  final String recommendedActionAr;
  final String? relatedOrderId;
  final String? relatedMaterialId;
  final double shortageQuantity;
  final PulseAlertStatus status;
  final DateTime createdAt;
  final DateTime? resolvedAt;

  const PulseAlert({
    required this.id,
    required this.type,
    required this.severity,
    required this.title,
    required this.titleAr,
    required this.explanation,
    required this.explanationAr,
    required this.recommendedAction,
    required this.recommendedActionAr,
    this.relatedOrderId,
    this.relatedMaterialId,
    this.shortageQuantity = 0.0,
    required this.status,
    required this.createdAt,
    this.resolvedAt,
  });

  bool get isOpen => status == PulseAlertStatus.open;
  bool get isResolved => status == PulseAlertStatus.resolved;

  String localizedTitle(bool isArabic) => isArabic ? titleAr : title;
  String localizedExplanation(bool isArabic) => isArabic ? explanationAr : explanation;
  String localizedAction(bool isArabic) => isArabic ? recommendedActionAr : recommendedAction;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'severity': severity.name,
      'title': title,
      'title_ar': titleAr,
      'explanation': explanation,
      'explanation_ar': explanationAr,
      'recommended_action': recommendedAction,
      'recommended_action_ar': recommendedActionAr,
      'related_order_id': relatedOrderId,
      'related_material_id': relatedMaterialId,
      'shortage_quantity': shortageQuantity,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
    };
  }

  factory PulseAlert.fromMap(Map<String, dynamic> map) {
    return PulseAlert(
      id: map['id'] as String,
      type: map['type'] as String,
      severity: PulseAlertSeverity.fromString(map['severity'] as String? ?? 'medium'),
      title: map['title'] as String,
      titleAr: map['title_ar'] as String? ?? map['title'] as String,
      explanation: map['explanation'] as String,
      explanationAr: map['explanation_ar'] as String? ?? map['explanation'] as String,
      recommendedAction: map['recommended_action'] as String,
      recommendedActionAr:
          map['recommended_action_ar'] as String? ?? map['recommended_action'] as String,
      relatedOrderId: map['related_order_id'] as String?,
      relatedMaterialId: map['related_material_id'] as String?,
      shortageQuantity: (map['shortage_quantity'] as num?)?.toDouble() ?? 0.0,
      status: PulseAlertStatus.fromString(map['status'] as String? ?? 'open'),
      createdAt: DateTime.parse(map['created_at'] as String),
      resolvedAt: map['resolved_at'] != null ? DateTime.parse(map['resolved_at'] as String) : null,
    );
  }
}
