import '../../domain/entities/money.dart';
import 'number_normalizer.dart';

/// Workshop production and order form field validators with bilingual Arabic/English error messaging
/// and automatic Arabic-Indic/Persian numeral normalization.
class FormValidators {
  FormValidators._();

  /// Validates that a string field is not empty.
  static String? Function(String?) required({
    String? message,
    bool isArabic = true,
  }) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return message ?? (isArabic ? 'هذا الحقل مطلوب' : 'This field is required');
      }
      return null;
    };
  }

  /// Validates that a numeric input is a positive number (> 0, or >= 0 if [allowZero] is true).
  static String? Function(String?) positiveNumber({
    bool allowZero = false,
    String? message,
    bool isArabic = true,
  }) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return message ?? (isArabic ? 'هذا الحقل مطلوب' : 'This field is required');
      }
      final numValue = NumberNormalizer.tryParseDouble(value);
      if (numValue == null) {
        return message ?? (isArabic ? 'يرجى إدخال رقم صحيح' : 'Please enter a valid number');
      }
      if (allowZero ? numValue < 0 : numValue <= 0) {
        return message ??
            (isArabic
                ? (allowZero ? 'يجب أن تكون القيمة صفر أو أكبر' : 'يجب أن تكون القيمة أكبر من الصفر')
                : (allowZero ? 'Value must be 0 or greater' : 'Value must be greater than zero'));
      }
      return null;
    };
  }

  /// Validates that a numeric input is a positive integer.
  static String? Function(String?) positiveInteger({
    bool allowZero = false,
    String? message,
    bool isArabic = true,
  }) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return message ?? (isArabic ? 'هذا الحقل مطلوب' : 'This field is required');
      }
      final intValue = NumberNormalizer.tryParseInt(value);
      if (intValue == null) {
        return message ?? (isArabic ? 'يرجى إدخال عدد صحيح' : 'Please enter a valid whole number');
      }
      if (allowZero ? intValue < 0 : intValue <= 0) {
        return message ??
            (isArabic
                ? (allowZero ? 'يجب أن يكون العدد صفر أو أكبر' : 'يجب أن يكون العدد أكبر من الصفر')
                : (allowZero ? 'Must be 0 or greater' : 'Must be greater than zero'));
      }
      return null;
    };
  }

  /// Validates an Egyptian mobile phone number (11 digits starting with 010, 011, 012, or 015).
  /// Normalizes Arabic-Indic digits and strips spaces/prefixes automatically.
  static String? Function(String?) egyptianPhone({
    String? message,
    bool isArabic = true,
  }) {
    final phoneRegex = RegExp(r'^01[0125][0-9]{8}$');

    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return message ?? (isArabic ? 'رقم الهاتف مطلوب' : 'Phone number is required');
      }
      final normalized = NumberNormalizer.normalizePhone(value);
      if (!phoneRegex.hasMatch(normalized)) {
        return message ??
            (isArabic
                ? 'رقم هاتف مصري غير صحيح (مثال: 01012345678)'
                : 'Invalid Egyptian mobile number (e.g., 01012345678)');
      }
      return null;
    };
  }

  /// Validates furniture dimensions in centimeters within realistic workshop manufacturing limits.
  static String? Function(String?) dimensionInLimits({
    num minCm = 5,
    num maxCm = 600,
    String? message,
    bool isArabic = true,
  }) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return message ?? (isArabic ? 'هذا المقاس مطلوب' : 'Dimension is required');
      }
      final numValue = NumberNormalizer.tryParseDouble(value);
      if (numValue == null) {
        return message ?? (isArabic ? 'يرجى إدخال مقاس صحيح' : 'Please enter a valid dimension');
      }
      if (numValue < minCm || numValue > maxCm) {
        return message ??
            (isArabic
                ? 'المقاس يجب أن يكون بين $minCm و $maxCm سم'
                : 'Dimension must be between $minCm and $maxCm cm');
      }
      return null;
    };
  }

  /// Validates that an advance deposit payment does not exceed the order total amount.
  static String? Function(String?) depositNotExceedingTotal({
    required Money totalAmount,
    String? message,
    bool isArabic = true,
  }) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) {
        return message ?? (isArabic ? 'مبلغ العربون مطلوب' : 'Deposit amount is required');
      }
      final numValue = NumberNormalizer.tryParseDouble(value);
      if (numValue == null) {
        return message ?? (isArabic ? 'يرجى إدخال مبلغ صحيح' : 'Please enter a valid amount');
      }
      if (numValue < 0) {
        return message ?? (isArabic ? 'لا يمكن أن يكون العربون سالباً' : 'Deposit cannot be negative');
      }
      final depositMoney = Money.fromEgp(numValue);
      if (depositMoney > totalAmount) {
        return message ??
            (isArabic
                ? 'لا يمكن أن يتجاوز العربون إجمالي الطلب (${totalAmount.format(isArabic: isArabic)})'
                : 'Deposit cannot exceed order total (${totalAmount.format(isArabic: isArabic)})');
      }
      return null;
    };
  }
}
