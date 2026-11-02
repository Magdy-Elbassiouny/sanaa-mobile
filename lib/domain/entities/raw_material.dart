import 'money.dart';

class RawMaterial {
  final String id;
  final String code;
  final String nameAr;
  final String nameEn;
  final String category;
  final String unit;
  final double currentStock;
  final double minThreshold;
  final Money averageCost;
  final DateTime updatedAt;

  const RawMaterial({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.category,
    required this.unit,
    required this.currentStock,
    required this.minThreshold,
    required this.averageCost,
    required this.updatedAt,
  });

  bool get isBelowMinThreshold => currentStock <= minThreshold;
  double get averageCostEgp => averageCost.inEgp;

  String localizedName(bool isArabic) => isArabic ? nameAr : nameEn;
}
