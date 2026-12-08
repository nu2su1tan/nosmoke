/// Разбирает число так, как его пишут люди: «2 000», «1 500,50», «1,5».
/// Возвращает null, если это не число.
double? parseDecimal(String input) {
  final cleaned = input.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
  return double.tryParse(cleaned);
}

/// Верхняя граница цены пачки: защищает расчёты от опечаток вроде лишних
/// нулей и от бесконечности.
const maxPackPrice = 10000000.0;

/// Цена пачки из поля ввода или null, если она не годится.
double? parsePackPrice(String input) {
  final v = parseDecimal(input);
  return v != null && v.isFinite && v > 0 && v < maxPackPrice ? v : null;
}
