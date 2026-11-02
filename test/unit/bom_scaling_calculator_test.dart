import 'package:flutter_test/flutter_test.dart';
import 'package:furniflow_ai/domain/entities/bom.dart';
import 'package:furniflow_ai/domain/entities/money.dart';
import 'package:furniflow_ai/domain/entities/order_bom.dart';
import 'package:furniflow_ai/domain/entities/order_item_specs.dart';
import 'package:furniflow_ai/domain/services/bom_scaling_calculator.dart';

void main() {
  group('BomScalingCalculator — Dimensional & Ratio Formulas', () {
    test('Calculates surface area correctly for rectangular bounding box', () {
      // 200 x 100 x 80 cm:
      // Area = 2 * (200*100 + 200*80 + 100*80) = 2 * (20000 + 16000 + 8000) = 2 * 44000 = 88000 cm²
      final area = BomScalingCalculator.calculateSurfaceArea(200, 100, 80);
      expect(area, equals(88000.0));
    });

    test('Calculates upholstery area correctly for seating and backrest', () {
      // Area = L*W + L*H = 200*100 + 200*80 = 20000 + 16000 = 36000 cm²
      final uph = BomScalingCalculator.calculateUpholsteryArea(200, 100, 80);
      expect(uph, equals(36000.0));
    });

    test('Computes surface area ratio scaling correctly', () {
      // Base: 200 x 100 x 80 -> Area = 88000
      // Custom: larger sofa 220 x 110 x 85
      // Area = 2 * (220*110 + 220*85 + 110*85) = 2 * (24200 + 18700 + 9350) = 2 * 52250 = 104500 cm²
      // Ratio = 104500 / 88000 = 1.1875 (+18.75%)
      final ratio = BomScalingCalculator.calculateScalingRatio(
        scalingType: BomScalingType.surfaceArea,
        baseLength: 200,
        baseWidth: 100,
        baseHeight: 80,
        customLength: 220,
        customWidth: 110,
        customHeight: 85,
      );

      expect(ratio, closeTo(104500.0 / 88000.0, 0.0001));
    });

    test('Fixed items always have a scaling ratio of 1.0 regardless of dimensions', () {
      final ratio = BomScalingCalculator.calculateScalingRatio(
        scalingType: BomScalingType.fixed,
        baseLength: 200,
        baseWidth: 100,
        baseHeight: 80,
        customLength: 300,
        customWidth: 150,
        customHeight: 120,
      );

      expect(ratio, equals(1.0));
    });

    test('Detects scaling type automatically from material unit and category', () {
      expect(
        BomScalingCalculator.detectScalingType(
          unit: 'طقم (Set)',
          materialName: 'مفصلات بلوم هيدروليك',
        ),
        equals(BomScalingType.fixed),
      );

      expect(
        BomScalingCalculator.detectScalingType(
          unit: 'متر طولي (m)',
          category: 'Upholstery',
          materialName: 'قماش مخملي تركي فاخر',
        ),
        equals(BomScalingType.fabric),
      );

      expect(
        BomScalingCalculator.detectScalingType(
          unit: 'متر مكعب (m3)',
          category: 'Timber',
          materialName: 'خشب زان روماني أحمر',
        ),
        equals(BomScalingType.surfaceArea),
      );
    });
  });

  group('BomScalingCalculator — Cost & Price Simulation', () {
    final sampleBaseBom = Bom(
      id: 'bom-base-01',
      productId: 'prod-01',
      version: '1.0',
      isActive: true,
      totalEstimatedCost: Money.fromEgp(20000),
      items: [
        // Wood: 0.5 m³ @ 28,000 EGP = 14,000 EGP
        BomItem(
          id: 'item-1',
          bomId: 'bom-base-01',
          materialNameAr: 'خشب زان روماني',
          materialNameEn: 'Beech Timber',
          unit: 'متر مكعب (m3)',
          standardQuantity: 0.5,
          scrapFactorPercent: 10.0,
          unitCost: Money.fromEgp(28000),
          workCenter: 'Carpentry',
        ),
        // Fabric: 10m @ 300 EGP = 3,000 EGP
        BomItem(
          id: 'item-2',
          bomId: 'bom-base-01',
          materialNameAr: 'قماش تنجيد مخمل',
          materialNameEn: 'Upholstery Fabric',
          unit: 'متر (m)',
          standardQuantity: 10.0,
          scrapFactorPercent: 5.0,
          unitCost: Money.fromEgp(300),
          workCenter: 'Upholstery',
        ),
        // Hardware: 1 set @ 1,500 EGP
        BomItem(
          id: 'item-3',
          bomId: 'bom-base-01',
          materialNameAr: 'إكسسوار ومقابض نحاسية',
          materialNameEn: 'Brass Handles',
          unit: 'طقم (Set)',
          standardQuantity: 1.0,
          scrapFactorPercent: 0.0,
          unitCost: Money.fromEgp(1500),
          workCenter: 'Assembly',
        ),
      ],
    );

    final specsSameSize = OrderItemSpecs(
      id: 'spec-01',
      orderId: 'so-01',
      orderItemId: 'item-01',
      productModel: 'Queen Salon',
      lengthCm: 200,
      widthCm: 100,
      heightCm: 80,
      woodType: 'خشب زان روماني',
      colorFinish: 'أستر بني مطفي',
      quantity: 1,
      createdAt: DateTime.now(),
    );

    test('Scales base BOM items with scrap factor into order BOM', () {
      final scaledBom = BomScalingCalculator.scaleBom(
        orderBomId: 'obom-01',
        orderId: 'so-01',
        version: 1,
        baseBom: sampleBaseBom,
        baseLength: 200,
        baseWidth: 100,
        baseHeight: 80,
        specs: specsSameSize,
        laborHours: 20.0,
        laborRatePerHour: Money.fromEgp(150), // 3,000 EGP labor
        overheadPercent: 10.0,
        targetMarginPercent: 20.0,
      );

      expect(scaledBom.items.length, equals(3));

      // Wood item: 0.5 * 1.0 * 1.10 = 0.55 m³ @ 28,000 = 15,400 EGP
      final woodItem = scaledBom.items[0];
      expect(woodItem.finalQuantity, closeTo(0.55, 0.001));
      expect(woodItem.lineCost, equals(Money.fromEgp(15400)));

      // Fabric item: 10.0 * 1.0 * 1.05 = 10.5 m @ 300 = 3,150 EGP
      final fabricItem = scaledBom.items[1];
      expect(fabricItem.finalQuantity, closeTo(10.5, 0.001));
      expect(fabricItem.lineCost, equals(Money.fromEgp(3150)));

      // Hardware item: 1.0 * 1.0 = 1.0 @ 1,500 = 1,500 EGP
      final hrdItem = scaledBom.items[2];
      expect(hrdItem.finalQuantity, equals(1.0));
      expect(hrdItem.lineCost, equals(Money.fromEgp(1500)));

      // Total Materials = 15400 + 3150 + 1500 = 20,050 EGP
      expect(scaledBom.materialsCost, equals(Money.fromEgp(20050)));

      // Labor Cost = 20 hrs * 150 EGP = 3,000 EGP
      expect(scaledBom.laborCost, equals(Money.fromEgp(3000)));

      // Overhead = 20,050 * 10% = 2,005 EGP
      expect(scaledBom.overheadCost, equals(Money.fromEgp(2005)));

      // Total Cost = 20050 + 3000 + 2005 = 25,055 EGP
      expect(scaledBom.totalCost, equals(Money.fromEgp(25055)));

      // Target Margin = 20%
      // Suggested Price = 25,055 / (1 - 0.20) = 25,055 / 0.80 = 31,318.75 EGP -> 3,131,875 piastres
      expect(scaledBom.suggestedPrice, equals(Money(3131875)));

      // Profit = 31,318.75 - 25,055 = 6,263.75 EGP
      expect(scaledBom.estimatedProfit, equals(Money(626375)));
    });

    test('Suggested price formula satisfies exact gross margin equation', () {
      final totalCost = Money.fromEgp(10000);
      const targetMargin = 25.0; // 25%

      final suggestedPrice = BomScalingCalculator.calculateSuggestedPrice(
        totalCost: totalCost,
        targetMarginPercent: targetMargin,
      );

      // Price = 10,000 / 0.75 = 13,333.33 EGP
      expect(suggestedPrice.inEgp, closeTo(13333.33, 0.05));

      final grossProfit = suggestedPrice.inPiastres - totalCost.inPiastres;
      final actualMarginPercent = (grossProfit / suggestedPrice.inPiastres) * 100;
      expect(actualMarginPercent, closeTo(targetMargin, 0.05));
    });
  });
}
