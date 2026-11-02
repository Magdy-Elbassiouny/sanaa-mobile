import 'package:intl/intl.dart';

/// Immutable domain value type representing money in integer piastres.
/// 1 EGP = 100 piastres.
class Money implements Comparable<Money> {
  final int piastres;

  static const Money zero = Money(0);

  const Money(this.piastres);

  factory Money.fromPiastres(int piastres) => Money(piastres);

  /// Converts standard EGP (pounds) to piastres with explicit rounding.
  factory Money.fromEgp(num egp) => Money((egp * 100).round());

  factory Money.fromNum(num value) => Money.fromEgp(value);

  double get inEgp => piastres / 100.0;
  int get inPiastres => piastres;

  Money operator +(Money other) => Money(piastres + other.piastres);
  Money operator -(Money other) => Money(piastres - other.piastres);
  Money operator -() => Money(-piastres);

  /// Multiply by quantity with explicit rounding to nearest piastre.
  Money multiplyByQuantity(num quantity) =>
      Money((piastres * quantity).round());

  /// Multiply by percentage (e.g. 14 for 14%, 5.5 for 5.5%) with explicit rounding.
  Money multiplyByPercentage(num percent) =>
      Money(((piastres * percent) / 100.0).round());

  Money operator *(num factor) => multiplyByQuantity(factor);

  bool operator <(Money other) => piastres < other.piastres;
  bool operator <=(Money other) => piastres <= other.piastres;
  bool operator >(Money other) => piastres > other.piastres;
  bool operator >=(Money other) => piastres >= other.piastres;

  @override
  int compareTo(Money other) => piastres.compareTo(other.piastres);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Money && other.piastres == piastres);

  @override
  int get hashCode => piastres.hashCode;

  /// Formats value as EGP with Arabic or English locale and standard currency symbol.
  String format({bool? isArabic, String? locale, bool showDecimals = false}) {
    final useArabic = isArabic ?? (locale == null || locale.toLowerCase().startsWith('ar'));
    final hasFractions = (piastres % 100) != 0;
    final pattern = (showDecimals || hasFractions) ? '#,##0.00' : '#,##0';
    final formatter = NumberFormat(pattern, useArabic ? 'ar' : 'en');
    final formatted = formatter.format(inEgp);
    return useArabic ? '$formatted ج.م' : '$formatted EGP';
  }

  @override
  String toString() => '${inEgp.toStringAsFixed(2)} EGP';
}
