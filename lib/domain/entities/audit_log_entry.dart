/// An immutable log record capturing critical factory lifecycle operations for compliance and governance.
class AuditLogEntry {
  final String id;
  final String action; // 'bom_approval', 'purchase_request_created', 'purchase_approved', 'purchase_rejected', 'goods_received', 'order_status_change'
  final String actorName;
  final String actorRole;
  final String entityType;
  final String entityId;
  final String details; // JSON or human-readable description of change / before-after
  final DateTime timestamp;

  const AuditLogEntry({
    required this.id,
    required this.action,
    required this.actorName,
    required this.actorRole,
    required this.entityType,
    required this.entityId,
    required this.details,
    required this.timestamp,
  });

  String localizedAction(bool isArabic) {
    switch (action) {
      case 'bom_approval':
      case 'bom_approved':
        return isArabic ? 'اعتماد مواصفات وتكلفة BOM' : 'BOM Cost & Specs Approved';
      case 'purchase_request_created':
        return isArabic ? 'إنشاء طلب شراء خامات' : 'Purchase Request Created';
      case 'purchase_approved':
        return isArabic ? 'اعتماد أمر الشراء' : 'Purchase Order Approved';
      case 'purchase_rejected':
        return isArabic ? 'رفض أمر الشراء' : 'Purchase Order Rejected';
      case 'goods_received':
        return isArabic ? 'استلام خامات بالمخزن' : 'Raw Materials Inbound Received';
      case 'stock_reserved':
        return isArabic ? 'حجز خامات لأمر تشغيل' : 'Stock Reserved for Order';
      case 'stock_released':
        return isArabic ? 'تحرير خامات محجوزة' : 'Stock Reservation Released';
      case 'order_status_change':
        return isArabic ? 'تحديث حالة طلبية' : 'Order Status Changed';
      default:
        return action;
    }
  }

  String actionDescription(bool isArabic) => localizedAction(isArabic);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'action': action,
      'actor_name': actorName,
      'actor_role': actorRole,
      'entity_type': entityType,
      'entity_id': entityId,
      'details': details,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory AuditLogEntry.fromMap(Map<String, dynamic> map) {
    return AuditLogEntry(
      id: map['id'] as String,
      action: map['action'] as String,
      actorName: map['actor_name'] as String,
      actorRole: map['actor_role'] as String,
      entityType: map['entity_type'] as String,
      entityId: map['entity_id'] as String,
      details: map['details'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }
}
