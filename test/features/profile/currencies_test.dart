import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/features/profile/domain/currencies.dart';

void main() {
  test('symbols and codes are unique, so a stored symbol maps back', () {
    expect(currencies.map((c) => c.symbol).toSet().length, currencies.length);
    expect(currencies.map((c) => c.code).toSet().length, currencies.length);
  });

  test('old stored symbols still resolve', () {
    for (final s in [
      '₸',
      '₽',
      '\$',
      '€',
      '£',
      '₴',
      'сом',
      'Br',
      '₺',
      '₹',
      'R\$',
    ]) {
      expect(currencyBySymbol(s), isNotNull, reason: s);
    }
    expect(currencyBySymbol('тг'), isNull); // своя
  });

  test('search matches code, symbol and names in any language', () {
    final kzt = currencyBySymbol('₸')!;
    expect(kzt.matches('kzt'), isTrue);
    expect(kzt.matches('тенге'), isTrue);
    expect(kzt.matches('теңге'), isTrue);
    expect(kzt.matches('Tenge'), isTrue);
    expect(kzt.matches('₸'), isTrue);
    expect(kzt.matches('рубль'), isFalse);
    expect(kzt.matches(''), isTrue);
  });

  test('every country default exists in the list', () {
    for (final cc in ['KZ', 'RU', 'UZ', 'US', 'DE', 'CA', 'JP']) {
      expect(currencyBySymbol(currencyForCountry(cc)!), isNotNull, reason: cc);
    }
  });

  test('names follow the UI language', () {
    final usd = currencyBySymbol('\$')!;
    expect(usd.name('ru'), 'Доллар США');
    expect(usd.name('kk'), 'АҚШ доллары');
    expect(usd.name('ja'), 'US dollar');
  });
}
