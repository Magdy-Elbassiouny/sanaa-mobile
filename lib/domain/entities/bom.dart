import 'money.dart';

class BomItem {
  final String id;
  final String bomId;
  final String materialNameAr;
  final String materialNameEn;
  final String unit;
  final double standardQuantity;
  final double scrapFactorPercent;
  final Money unitCost;
  final String workCenter;

  const BomItem({
    required this.id,
    required this.bomId,
    required this.materialNameAr,
    required this.materialNameEn,
    required this.unit,
    required this.standardQuantity,
    required this.scrapFactorPercent,
    required this.unitCost,
    required this.workCenter,
  });

  Money get lineCost =>
      unitCost.multiplyByQuantity(standardQuantity * (1 + scrapFactorPercent / 100.0));

  double get lineCostEgp => lineCost.inEgp;

  String localizedMaterialName(bool isArabic) =>
      isArabic ? materialNameAr : materialNameEn;
}

class Bom {
  final String id;
  final String productId;
  final String version;
  final Money totalEstimatedCost;
  final String? notes;
  final bool isActive;
  final List<BomItem> items;

  const Bom({
    required this.id,
    required this.productId,
    required this.version,
    required this.totalEstimatedCost,
    this.notes,
    required this.isActive,
    this.items = const [],
  });

  double get totalEstimatedCostEgp => totalEstimatedCost.inEgp;
}
