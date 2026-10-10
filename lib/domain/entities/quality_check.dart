enum QcResult {
  passed,
  rework,
  rejected;

  String localized(bool isArabic) {
    switch (this) {
      case QcResult.passed:
        return isArabic ? 'مطابق للمواصفات' : 'Passed';
      case QcResult.rework:
        return isArabic ? 'يحتاج تعديل / Rework' : 'Rework';
      case QcResult.rejected:
        return isArabic ? 'مرفوض / خردة' : 'Rejected';
    }
  }

  static QcResult fromString(String val) {
    return QcResult.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => QcResult.passed,
    );
  }
}

class QualityCheck {
  final String id;
  final String moId;
  final String? workOrderId;
  final String inspectorName;
  final QcResult result;
  final String? defectCode;
  final String? notes;
  final DateTime timestamp;

  const QualityCheck({
    required this.id,
    required this.moId,
    this.workOrderId,
    required this.inspectorName,
    required this.result,
    this.defectCode,
    this.notes,
    required this.timestamp,
  });
}
