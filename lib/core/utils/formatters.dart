import 'package:intl/intl.dart';
import '../../domain/entities/money.dart';

class Formatters {
  static String currency(dynamic amount, {bool isArabic = true}) {
    if (amount is Money) {
      return amount.format(isArabic: isArabic);
    }
    final numValue = (amount as num?)?.toDouble() ?? 0.0;
    return Money.fromEgp(numValue).format(isArabic: isArabic);
  }

  static String date(DateTime dateTime, {bool isArabic = true}) {
    final formatter = DateFormat("dd/MM/yyyy", isArabic ? "ar" : "en");
    return formatter.format(dateTime);
  }

  static String number(num value, {bool isArabic = true}) {
    final formatter = NumberFormat("#,##0", isArabic ? "ar" : "en");
    return formatter.format(value);
  }

  static String percent(double value) {
    return "${(value * 100).toStringAsFixed(1)}%";
  }
}
