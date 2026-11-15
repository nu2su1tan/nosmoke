import 'package:flutter/widgets.dart';

import 'app_localizations.dart';
import 'app_localizations_ru.dart';

AppL10n _current = AppL10nRu();

/// Строки текущего языка для кода без доступа к `BuildContext` (домен,
/// форматтеры, тексты напоминаний). Обновляется приложением при смене языка.
/// До запуска приложения (юнит-тесты) это русский.
AppL10n get tr => _current;

void setCurrentL10n(AppL10n l) => _current = l;

/// Чтобы не тянуть `AppL10n.of` в каждый виджет.
extension L10nContext on BuildContext {
  AppL10n get l10n => AppL10n.of(this);
}

/// Страна из локали устройства («GB» для en_GB). Берём её не из `Localizations`:
/// там локаль уже сведена к поддерживаемому языку и страны нет.
String? deviceCountryCode() =>
    WidgetsBinding.instance.platformDispatcher.locale.countryCode;
