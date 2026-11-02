import 'money.dart';

enum StockMoveType {
  inboundReceipt,
  issueToProduction,
  scrapLoss,
  inventoryAdjustment;

  String localized(bool isArabic) {
    switch (this) {
      case StockMoveType.inboundReceipt:
        return isArabic ? 'وارد مخزن' : 'Inbound Receipt';
      case StockMoveType.issueToProduction:
        return isArabic ? 'صرف لتشغيل' : 'Issue to Production';
      case StockMoveType.scrapLoss:
        return isArabic ? 'فاقد وهدر' : 'Scrap Loss';
      case StockMoveType.inventoryAdjustment:
        return isArabic ? 'تسوية جرد' : 'Adjustment';
    }
  }

  static StockMoveType fromString(String val) {
    return StockMoveType.values.firstWhere(
      (e) => e.name.toLowerCase() == val.toLowerCase(),
      orElse: () => StockMoveType.issueToProduction,
    );
  }
}

class StockMove {
  final String id;
  final String materialId;
  final String? moId;
  final StockMoveType moveType;
  final double quantity;
  final Money costPerUnit;
  final DateTime timestamp;
  final String recordedBy;
  final String? materialName;

  const StockMove({
    required this.id,
    required this.materialId,
    this.moId,
    required this.moveType,
    required this.quantity,
    required this.costPerUnit,
    required this.timestamp,
    required this.recordedBy,
    this.materialName,
  });

  Money get totalCost => costPerUnit.multiplyByQuantity(quantity);
  double get costPerUnitEgp => costPerUnit.inEgp;
  double get totalCostEgp => totalCost.inEgp;
}
