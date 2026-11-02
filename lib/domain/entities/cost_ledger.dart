import 'money.dart';

enum CostCategory {
  rawMaterial,
  directLabor,
  machineTime,
  indirectOverhead;

  String localized(bool isArabic) {
    switch (this) {
      case CostCategory.rawMaterial:
        return isArabic ? 'خامات ومواد مباشرة' : 'Raw Materials';
      case CostCategory.directLabor:
        return isArabic ? 'أجور صناع وعمالة' : 'Direct Labor';
      case CostCategory.machineTime:
        return isArabic ? 'تشغيل ماكينات وCNC' : 'Machine Time';
      case CostCategory.indirectOverhead:
        return isArabic ? 'تكاليف غير مباشرة ومرافق' : 'Overhead';
    }
  }

  static CostCategory fromString(String val) {
    return CostCategory.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => CostCategory.rawMaterial,
    );
  }
}

class CostLedger {
  final String id;
  final String moId;
  final CostCategory category;
  final Money amount;
  final String? description;
  final DateTime timestamp;

  const CostLedger({
    required this.id,
    required this.moId,
    required this.category,
    required this.amount,
    this.description,
    required this.timestamp,
  });

  double get amountEgp => amount.inEgp;
}
