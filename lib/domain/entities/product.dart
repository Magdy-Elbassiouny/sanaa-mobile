import 'money.dart';

class Product {
  final String id;
  final String sku;
  final String nameAr;
  final String nameEn;
  final String category;
  final String woodType;
  final String dimensions;
  final Money basePrice;
  final String? imageUrl;
  final DateTime createdAt;

  const Product({
    required this.id,
    required this.sku,
    required this.nameAr,
    required this.nameEn,
    required this.category,
    required this.woodType,
    required this.dimensions,
    required this.basePrice,
    this.imageUrl,
    required this.createdAt,
  });

  double get basePriceEgp => basePrice.inEgp;

  String localizedName(bool isArabic) => isArabic ? nameAr : nameEn;
}
