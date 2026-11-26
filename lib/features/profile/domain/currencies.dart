/// Валюта из справочника. В профиле хранится [symbol] — так деньги
/// и показываются по всему приложению.
class Currency {
  const Currency(this.code, this.symbol, this.en, this.ru, this.kk);

  /// Код ISO 4217: KZT, USD.
  final String code;
  final String symbol;
  final String en;
  final String ru;
  final String kk;

  /// Название на языке интерфейса («ru», «kk», остальное — английский).
  String name(String lang) => switch (lang) {
    'ru' => ru,
    'kk' => kk,
    _ => en,
  };

  /// Подходит ли под поисковый запрос: код, символ или название на любом языке.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [code, symbol, en, ru, kk].any((s) => s.toLowerCase().contains(q));
  }
}

/// Справочник: сначала валюты СНГ и самые частые, дальше по алфавиту кода.
/// Символы не повторяются, чтобы по сохранённому символу однозначно
/// найти валюту.
const currencies = [
  Currency(
    'KZT',
    '₸',
    'Kazakhstani tenge',
    'Казахстанский тенге',
    'Қазақстан теңгесі',
  ),
  Currency('RUB', '₽', 'Russian ruble', 'Российский рубль', 'Ресей рублі'),
  Currency('USD', '\$', 'US dollar', 'Доллар США', 'АҚШ доллары'),
  Currency('EUR', '€', 'Euro', 'Евро', 'Еуро'),
  Currency('KGS', 'сом', 'Kyrgyz som', 'Киргизский сом', 'Қырғыз сомы'),
  Currency('UZS', 'сўм', 'Uzbek som', 'Узбекский сум', 'Өзбек сомы'),
  Currency(
    'BYN',
    'Br',
    'Belarusian ruble',
    'Белорусский рубль',
    'Беларусь рублі',
  ),
  Currency(
    'UAH',
    '₴',
    'Ukrainian hryvnia',
    'Украинская гривна',
    'Украина гривнасы',
  ),
  Currency(
    'AZN',
    '₼',
    'Azerbaijani manat',
    'Азербайджанский манат',
    'Әзірбайжан манаты',
  ),
  Currency('GEL', '₾', 'Georgian lari', 'Грузинский лари', 'Грузин лариі'),
  Currency('AMD', '֏', 'Armenian dram', 'Армянский драм', 'Армян драмы'),
  Currency(
    'TJS',
    'смн',
    'Tajikistani somoni',
    'Таджикский сомони',
    'Тәжік сомониі',
  ),
  Currency('TRY', '₺', 'Turkish lira', 'Турецкая лира', 'Түрік лирасы'),
  Currency('GBP', '£', 'British pound', 'Британский фунт', 'Британ фунты'),
  Currency('AED', 'AED', 'UAE dirham', 'Дирхам ОАЭ', 'БАӘ дирхамы'),
  Currency(
    'AUD',
    'A\$',
    'Australian dollar',
    'Австралийский доллар',
    'Австралия доллары',
  ),
  Currency(
    'BRL',
    'R\$',
    'Brazilian real',
    'Бразильский реал',
    'Бразилия реалы',
  ),
  Currency(
    'CAD',
    'C\$',
    'Canadian dollar',
    'Канадский доллар',
    'Канада доллары',
  ),
  Currency(
    'CHF',
    'CHF',
    'Swiss franc',
    'Швейцарский франк',
    'Швейцария франкі',
  ),
  Currency('CNY', '¥', 'Chinese yuan', 'Китайский юань', 'Қытай юані'),
  Currency('CZK', 'Kč', 'Czech koruna', 'Чешская крона', 'Чех кронасы'),
  Currency('INR', '₹', 'Indian rupee', 'Индийская рупия', 'Үнді рупиясы'),
  Currency('JPY', 'JP¥', 'Japanese yen', 'Японская иена', 'Жапон иенасы'),
  Currency(
    'KRW',
    '₩',
    'South Korean won',
    'Южнокорейская вона',
    'Оңтүстік Корея воны',
  ),
  Currency('PLN', 'zł', 'Polish zloty', 'Польский злотый', 'Польша злотыйы'),
];

/// Валюта по сохранённому символу; null — своя, введённая вручную.
Currency? currencyBySymbol(String symbol) {
  for (final c in currencies) {
    if (c.symbol == symbol) return c;
  }
  return null;
}

const _byCountry = {
  'KZ': '₸',
  'RU': '₽',
  'KG': 'сом',
  'UZ': 'сўм',
  'BY': 'Br',
  'UA': '₴',
  'AZ': '₼',
  'GE': '₾',
  'AM': '֏',
  'TJ': 'смн',
  'TR': '₺',
  'GB': '£',
  'AE': 'AED',
  'AU': 'A\$',
  'BR': 'R\$',
  'CA': 'C\$',
  'CH': 'CHF',
  'CN': '¥',
  'CZ': 'Kč',
  'IN': '₹',
  'JP': 'JP¥',
  'KR': '₩',
  'PL': 'zł',
  'US': '\$',
  'DE': '€',
  'FR': '€',
  'ES': '€',
  'IT': '€',
  'NL': '€',
  'PT': '€',
  'AT': '€',
  'BE': '€',
  'IE': '€',
  'FI': '€',
  'GR': '€',
  'LT': '€',
  'LV': '€',
  'EE': '€',
};

/// Валюта по стране из локали устройства («en_US» → «$»). Если страна
/// неизвестна, возвращает null: пусть пользователь выберет сам.
String? currencyForCountry(String? countryCode) =>
    countryCode == null ? null : _byCountry[countryCode.toUpperCase()];

/// Примерная цена пачки в местной валюте: чтобы поле не стартовало с цифры,
/// которая выглядит абсурдно (2000 при долларах).
double defaultPackPrice(String currency) => switch (currency) {
  '₸' => 1500,
  '₽' => 250,
  '₴' => 100,
  'сом' => 200,
  'сўм' => 25000,
  'смн' => 25,
  '₼' => 6,
  '₾' => 9,
  '֏' => 1200,
  'Br' => 6,
  '₺' => 100,
  '₹' => 300,
  'R\$' => 12,
  '£' => 12,
  'AED' => 30,
  'CHF' => 9,
  '¥' => 25,
  'JP¥' => 600,
  '₩' => 4500,
  'Kč' => 150,
  'zł' => 20,
  'A\$' => 35,
  'C\$' => 16,
  '\$' || '€' => 7,
  _ => 2000,
};
