import 'package:flutter_test/flutter_test.dart';
import 'package:furniflow_ai/core/utils/form_validators.dart';
import 'package:furniflow_ai/core/utils/number_normalizer.dart';
import 'package:furniflow_ai/domain/entities/money.dart';

void main() {
  group('NumberNormalizer Tests', () {
    test('Normalizes Arabic-Indic digits to ASCII 0-9', () {
      expect(NumberNormalizer.normalize('٠١٢٣٤٥٦٧٨٩'), equals('0123456789'));
      expect(NumberNormalizer.normalize('طلب رقم ٢٠٢٤'), equals('طلب رقم 2024'));
    });

    test('Normalizes Eastern Arabic-Indic (Persian) digits to ASCII 0-9', () {
      expect(NumberNormalizer.normalize('۰۱۲۳۴۵۶۷۸۹'), equals('0123456789'));
    });

    test('Normalizes Arabic decimal separator (٫) and commas to dot (.)', () {
      expect(NumberNormalizer.normalize('١٥٫٥'), equals('15.5'));
      expect(NumberNormalizer.normalize('125,75'), equals('125.75'));
      expect(NumberNormalizer.normalize('٣٫١٤'), equals('3.14'));
    });

    test('Strips thousand separators (٬) and parses spaced numbers', () {
      expect(NumberNormalizer.normalize('١٬٢٥٠٫٥٠'), equals('1250.50'));
      expect(NumberNormalizer.tryParseDouble('10 000'), equals(10000.0));
    });

    test('tryParseDouble handles Arabic-Indic and Eastern digits correctly', () {
      expect(NumberNormalizer.tryParseDouble('٢٥٠٠٠'), equals(25000.0));
      expect(NumberNormalizer.tryParseDouble('١٥٫٧٥'), equals(15.75));
      expect(NumberNormalizer.tryParseDouble('invalid'), isNull);
      expect(NumberNormalizer.tryParseDouble(''), isNull);
      expect(NumberNormalizer.tryParseDouble(null), isNull);
    });

    test('tryParseInt handles Arabic digits correctly', () {
      expect(NumberNormalizer.tryParseInt('١٢'), equals(12));
      expect(NumberNormalizer.tryParseInt('۳۵'), equals(35));
      expect(NumberNormalizer.tryParseInt('١٢٫٥'), isNull);
    });

    test('normalizePhone cleans up Egyptian phone numbers', () {
      expect(NumberNormalizer.normalizePhone('01012345678'), equals('01012345678'));
      expect(NumberNormalizer.normalizePhone('٠١١٢٣٤٥٦٧٨٩'), equals('01123456789'));
      expect(NumberNormalizer.normalizePhone('+201223456789'), equals('01223456789'));
      expect(NumberNormalizer.normalizePhone('00201523456789'), equals('01523456789'));
      expect(NumberNormalizer.normalizePhone('010-1234-5678'), equals('01012345678'));
    });
  });

  group('FormValidators Tests', () {
    test('required validator detects empty and whitespace strings', () {
      final validatorAr = FormValidators.required(isArabic: true);
      final validatorEn = FormValidators.required(isArabic: false);

      expect(validatorAr(''), equals('هذا الحقل مطلوب'));
      expect(validatorAr('   '), equals('هذا الحقل مطلوب'));
      expect(validatorAr(null), equals('هذا الحقل مطلوب'));
      expect(validatorAr('صالون ملكي'), isNull);

      expect(validatorEn(''), equals('This field is required'));
      expect(validatorEn('Damietta'), isNull);
    });

    test('positiveNumber validator handles Arabic numerals and zero boundary', () {
      final valNoZero = FormValidators.positiveNumber(allowZero: false, isArabic: true);
      final valAllowZero = FormValidators.positiveNumber(allowZero: true, isArabic: true);

      expect(valNoZero('١٥٠'), isNull);
      expect(valNoZero('12.5'), isNull);
      expect(valNoZero('٠'), isNotNull);
      expect(valNoZero('-5'), isNotNull);
      expect(valNoZero('abc'), isNotNull);

      expect(valAllowZero('٠'), isNull);
      expect(valAllowZero('0'), isNull);
      expect(valAllowZero('-1'), isNotNull);
    });

    test('positiveInteger validator ensures integer values', () {
      final valInt = FormValidators.positiveInteger(isArabic: true);

      expect(valInt('٥'), isNull);
      expect(valInt('10'), isNull);
      expect(valInt('5.5'), isNotNull);
      expect(valInt('٥٫٥'), isNotNull);
      expect(valInt('0'), isNotNull);
    });

    test('egyptianPhone validates valid operator codes and lengths', () {
      final valPhone = FormValidators.egyptianPhone(isArabic: true);

      // Valid: 010 (Vodafone), 011 (Etisalat), 012 (Orange), 015 (WE)
      expect(valPhone('01012345678'), isNull);
      expect(valPhone('٠١١٢٣٤٥٦٧٨٩'), isNull);
      expect(valPhone('+201223456789'), isNull);
      expect(valPhone('01555554444'), isNull);

      // Invalid operator prefix: 013, 014, 019
      expect(valPhone('01312345678'), isNotNull);
      expect(valPhone('01412345678'), isNotNull);

      // Invalid length: 10 or 12 digits
      expect(valPhone('0101234567'), isNotNull);
      expect(valPhone('010123456789'), isNotNull);
    });

    test('dimensionInLimits validates sensible furniture dimensions in cm', () {
      final valDim = FormValidators.dimensionInLimits(minCm: 10, maxCm: 400, isArabic: true);

      expect(valDim('١٢٠'), isNull);
      expect(valDim('200.5'), isNull);
      expect(valDim('5'), isNotNull); // below 10cm
      expect(valDim('500'), isNotNull); // above 400cm
    });

    test('depositNotExceedingTotal validates advance against order total', () {
      final total = Money.fromEgp(50000);
      final valDeposit = FormValidators.depositNotExceedingTotal(
        totalAmount: total,
        isArabic: true,
      );

      // Valid advance <= 50,000 EGP
      expect(valDeposit('٢٠٠٠٠'), isNull);
      expect(valDeposit('50000'), isNull);
      expect(valDeposit('0'), isNull);

      // Invalid advance > 50,000 EGP
      expect(valDeposit('٥٥٠٠٠'), isNotNull);
      expect(valDeposit('50001'), isNotNull);
      expect(valDeposit('-100'), isNotNull);
    });
  });
}
