enum AiInsightType {
  timberNestingWaste,
  shopFloorBottleneck,
  costVarianceWarning,
  deliveryDelayRisk;

  String localized(bool isArabic) {
    switch (this) {
      case AiInsightType.timberNestingWaste:
        return isArabic
            ? 'تحسين هدر قص الخشب (Nesting)'
            : 'Timber Nesting Optimization';
      case AiInsightType.shopFloorBottleneck:
        return isArabic ? 'تكدس خطوط الإنتاج' : 'Shop Floor Bottleneck';
      case AiInsightType.costVarianceWarning:
        return isArabic ? 'انحراف تكلفة الخامات' : 'Cost Variance Alert';
      case AiInsightType.deliveryDelayRisk:
        return isArabic ? 'خطر تأخير موعد التسليم' : 'Delivery Delay Risk';
    }
  }
}

class AiInsight {
  final String id;
  final AiInsightType type;
  final String titleAr;
  final String titleEn;
  final String descriptionAr;
  final String descriptionEn;
  final String recommendationAr;
  final String recommendationEn;
  final double estimatedSavingsEgp;
  final DateTime createdAt;

  const AiInsight({
    required this.id,
    required this.type,
    required this.titleAr,
    required this.titleEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.recommendationAr,
    required this.recommendationEn,
    required this.estimatedSavingsEgp,
    required this.createdAt,
  });

  String localizedTitle(bool isArabic) => isArabic ? titleAr : titleEn;
  String localizedDescription(bool isArabic) =>
      isArabic ? descriptionAr : descriptionEn;
  String localizedRecommendation(bool isArabic) =>
      isArabic ? recommendationAr : recommendationEn;
}
