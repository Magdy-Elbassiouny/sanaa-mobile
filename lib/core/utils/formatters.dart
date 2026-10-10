import 'package:intl/intl.dart';

class Formatters {
  static String currency(double amount, {bool isArabic = true}) {
    final formatter = NumberFormat("#,##0", isArabic ? "ar" : "en");
    final formattedNumber = formatter.format(amount);
    return isArabic ? "$formattedNumber ج.م" : "EGP $formattedNumber";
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
