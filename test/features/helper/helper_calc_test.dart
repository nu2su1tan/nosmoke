import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/features/helper/domain/helper_calc.dart';

void main() {
  test('20 в день по 1000 за пачку: 1000 в день, 365000 в год', () {
    const c = HelperCalc(cigsPerDay: 20, packPrice: 1000);
    expect(c.perDay, 1000);
    expect(c.perMonth, 30000);
    expect(c.perYear, 365000);
    expect(c.perTenYears, 3650000);
    expect(c.cigsPerYear, 7300);
  });

  test('пачка из нуля сигарет не даёт деления на ноль', () {
    const c = HelperCalc(cigsPerDay: 10, packPrice: 500, cigsPerPack: 0);
    expect(c.perDay, 0);
  });
}
