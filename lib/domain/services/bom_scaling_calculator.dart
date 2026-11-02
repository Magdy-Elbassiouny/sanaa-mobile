import '../entities/bom.dart';
import '../entities/money.dart';
import '../entities/order_bom.dart';
import '../entities/order_item_specs.dart';

/// Industrial BOM dimensional scaling and manufacturing cost simulator for Egyptian furniture workshops.
class BomScalingCalculator {
  const BomScalingCalculator();

  /// Calculates surface area in cm²: 2 * (L*W + L*H + W*H)
  static double calculateSurfaceArea(double l, double w, double h) {
    if (l <= 0 || w <= 0 || h <= 0) return 0.0;
    return 2 * (l * w + l * h + w * h);
  }

  /// Calculates upholstery area in cm²: L*W + L*H (seating surface + backrest)
  static double calculateUpholsteryArea(double l, double w, double h) {
    if (l <= 0 || w <= 0 || h <= 0) return 0.0;
    return (l * w + l * h);
  }

  /// Calculates the scaling ratio between custom specifications and standard base model dimensions.
  static double calculateScalingRatio({
    required BomScalingType scalingType,
    required double baseLength,
    required double baseWidth,
    required double baseHeight,
    required double customLength,
    required double customWidth,
    required double customHeight,
  }) {
    switch (scalingType) {
      case BomScalingType.fixed:
        return 1.0;

      case BomScalingType.surfaceArea:
        final baseArea = calculateSurfaceArea(baseLength, baseWidth, baseHeight);
        final customArea = calculateSurfaceArea(customLength, customWidth, customHeight);
        if (baseArea <= 0) return 1.0;
        return customArea / baseArea;

      case BomScalingType.fabric:
        final baseUph = calculateUpholsteryArea(baseLength, baseWidth, baseHeight);
        final customUph = calculateUpholsteryArea(customLength, customWidth, customHeight);
        if (baseUph <= 0) return 1.0;
        return customUph / baseUph;
    }
  }

  /// Categorizes a base BOM item into its appropriate scaling category.
  static BomScalingType detectScalingType({
    required String unit,
    String? category,
    required String materialName,
  }) {
    final lowerUnit = unit.toLowerCase();
    final lowerName = materialName.toLowerCase();
    final lowerCat = (category ?? '').toLowerCase();

    // Hardware and accessories are always fixed per piece/set
    if (lowerCat.contains('hardware') ||
        lowerUnit.contains('set') ||
        lowerUnit.contains('طقم') ||
        lowerUnit.contains('piece') ||
        lowerUnit.contains('قطعة') ||
        lowerName.contains('مقبض') ||
        lowerName.contains('مفصل') ||
        lowerName.contains('إكسسوار') ||
        lowerName.contains('slides') ||
        lowerName.contains('hinges')) {
      return BomScalingType.fixed;
    }

    // Upholstery fabric, velvet, foam
    if (lowerCat.contains('upholstery') ||
        lowerName.contains('قماش') ||
        lowerName.contains('مخمل') ||
        lowerName.contains('جلد') ||
        lowerName.contains('إسفنج') ||
        lowerName.contains('fabric') ||
        lowerName.contains('velvet') ||
        lowerName.contains('foam')) {
      return BomScalingType.fabric;
    }

    // Solid wood, MDF boards, veneer, lacquer, stains
    return BomScalingType.surfaceArea;
  }

  /// Generates a scaled OrderBom from a base product BOM and customer custom dimensions.
  static OrderBom scaleBom({
    required String orderBomId,
    required String orderId,
    required int version,
    required Bom baseBom,
    required double baseLength,
    required double baseWidth,
    required double baseHeight,
    required OrderItemSpecs specs,
    double defaultWastePercent = 10.0,
    double laborHours = 35.0,
    Money laborRatePerHour = const Money(15000), // 150.00 EGP / hr
    double overheadPercent = 15.0,
    double targetMarginPercent = 25.0,
    bool isApproved = false,
  }) {
    final List<OrderBomItem> scaledItems = [];

    for (int i = 0; i < baseBom.items.length; i++) {
      final baseItem = baseBom.items[i];
      final scalingType = detectScalingType(
        unit: baseItem.unit,
        materialName: baseItem.materialNameAr,
      );

      final ratio = calculateScalingRatio(
        scalingType: scalingType,
        baseLength: baseLength,
        baseWidth: baseWidth,
        baseHeight: baseHeight,
        customLength: specs.lengthCm,
        customWidth: specs.widthCm,
        customHeight: specs.heightCm,
      );

      final scaledQty = baseItem.standardQuantity * ratio;
      final wasteFactor = scalingType == BomScalingType.fixed
          ? baseItem.scrapFactorPercent
          : (baseItem.scrapFactorPercent > 0
              ? baseItem.scrapFactorPercent
              : defaultWastePercent);
      final finalQty = scaledQty * (1 + wasteFactor / 100.0) * specs.quantity;

      // Line cost in piastres with proper rounding
      final lineCost = Money((baseItem.unitCost.inPiastres * finalQty).round());

      scaledItems.add(
        OrderBomItem(
          id: '$orderBomId-item-${i + 1}',
          orderBomId: orderBomId,
          materialId: baseItem.id,
          materialNameAr: baseItem.materialNameAr,
          materialNameEn: baseItem.materialNameEn,
          scalingType: scalingType,
          baseQuantity: baseItem.standardQuantity,
          scaledQuantity: scaledQty,
          wasteFactorPercent: wasteFactor,
          finalQuantity: finalQty,
          unit: baseItem.unit,
          unitCost: baseItem.unitCost,
          lineCost: lineCost,
        ),
      );
    }

    return calculateTotals(
      orderBomId: orderBomId,
      orderId: orderId,
      version: version,
      items: scaledItems,
      wastePercent: defaultWastePercent,
      laborHours: laborHours,
      laborRatePerHour: laborRatePerHour,
      overheadPercent: overheadPercent,
      targetMarginPercent: targetMarginPercent,
      isApproved: isApproved,
    );
  }

  /// Recalculates cost totals and suggested selling price with live parameter overrides.
  static OrderBom calculateTotals({
    required String orderBomId,
    required String orderId,
    required int version,
    required List<OrderBomItem> items,
    required double wastePercent,
    required double laborHours,
    required Money laborRatePerHour,
    required double overheadPercent,
    required double targetMarginPercent,
    bool isApproved = false,
    String? approvedBy,
    DateTime? approvedAt,
    DateTime? createdAt,
  }) {
    // 1. Total Materials Cost
    final materialsCost = items.fold<Money>(
      Money.zero,
      (sum, item) => sum + item.lineCost,
    );

    // 2. Labor Cost = hours * rate
    final laborCost = laborRatePerHour.multiplyByQuantity(laborHours);

    // 3. Overhead Cost = materialsCost * overheadPercent
    final overheadCost = materialsCost.multiplyByPercentage(overheadPercent);

    // 4. Total Cost = Materials + Labor + Overhead
    final totalCost = materialsCost + laborCost + overheadCost;

    // 5. Suggested Selling Price for Target Margin M%:
    // Price = TotalCost / (1 - M/100)
    final suggestedPrice = calculateSuggestedPrice(
      totalCost: totalCost,
      targetMarginPercent: targetMarginPercent,
    );

    return OrderBom(
      id: orderBomId,
      orderId: orderId,
      version: version,
      isApproved: isApproved,
      items: items,
      materialsCost: materialsCost,
      wastePercent: wastePercent,
      laborHours: laborHours,
      laborRatePerHour: laborRatePerHour,
      laborCost: laborCost,
      overheadPercent: overheadPercent,
      overheadCost: overheadCost,
      totalCost: totalCost,
      targetMarginPercent: targetMarginPercent,
      suggestedPrice: suggestedPrice,
      approvedBy: approvedBy,
      approvedAt: approvedAt,
      createdAt: createdAt ?? DateTime.now(),
    );
  }

  /// Computes suggested selling price for a given cost and target margin percentage.
  /// Suggested Price = totalCost / (1 - margin/100)
  static Money calculateSuggestedPrice({
    required Money totalCost,
    required double targetMarginPercent,
  }) {
    if (totalCost.inPiastres <= 0) return Money.zero;
    if (targetMarginPercent <= 0) return totalCost;
    if (targetMarginPercent >= 99.0) targetMarginPercent = 99.0;

    final divisor = 1.0 - (targetMarginPercent / 100.0);
    final pricePiastres = (totalCost.inPiastres / divisor).round();
    return Money(pricePiastres);
  }
}
