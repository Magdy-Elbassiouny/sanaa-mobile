enum ApprovalDecision {
  approved,
  rejected;

  String localized(bool isArabic) {
    switch (this) {
      case ApprovalDecision.approved:
        return isArabic ? 'معتمد' : 'Approved';
      case ApprovalDecision.rejected:
        return isArabic ? 'مرفوض' : 'Rejected';
    }
  }

  static ApprovalDecision fromString(String val) {
    return ApprovalDecision.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => ApprovalDecision.approved,
    );
  }
}

/// Record of managerial authorization or rejection for purchasing or BOM locked versions.
class Approval {
  final String id;
  final String entityType; // 'purchase_request', 'order_bom'
  final String entityId;
  final ApprovalDecision decision;
  final String userName;
  final String userRole;
  final String? note;
  final DateTime createdAt;

  const Approval({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.decision,
    required this.userName,
    required this.userRole,
    this.note,
    required this.createdAt,
  });

  bool get isApproved => decision == ApprovalDecision.approved;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entity_type': entityType,
      'entity_id': entityId,
      'decision': decision.name,
      'user_name': userName,
      'user_role': userRole,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Approval.fromMap(Map<String, dynamic> map) {
    return Approval(
      id: map['id'] as String,
      entityType: map['entity_type'] as String,
      entityId: map['entity_id'] as String,
      decision: ApprovalDecision.fromString(map['decision'] as String? ?? 'approved'),
      userName: map['user_name'] as String,
      userRole: map['user_role'] as String,
      note: map['note'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
