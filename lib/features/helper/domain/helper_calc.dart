/// Сколько тратит на сигареты человек, которому мы хотим помочь.
class HelperCalc {
  const HelperCalc({
    required this.cigsPerDay,
    required this.packPrice,
    this.cigsPerPack = 20,
  });

  final int cigsPerDay;
  final double packPrice;
  final int cigsPerPack;

  double get perDay =>
      cigsPerPack <= 0 ? 0 : packPrice / cigsPerPack * cigsPerDay;
  double get perMonth => perDay * 30;
  double get perYear => perDay * 365;
  double get perTenYears => perYear * 10;
  int get cigsPerYear => cigsPerDay * 365;
}
