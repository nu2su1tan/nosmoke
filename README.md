# NoSmoke

Помощник, чтобы бросить курить: счётчик дней без сигарет, SOS при тяге,
дневник, таймлайн здоровья, достижения и челленджи. iOS и Android.

Все данные хранятся только на устройстве: ни аккаунтов, ни собственного
сервера, ни рекламы.

## Возможности

- Счётчик дней без сигарет, сэкономленные деньги, не выкуренные сигареты, время жизни.
- Два режима отказа: сразу или постепенно (лимит снижается по неделям).
- SOS при тяге: дыхание, таймер, звонок другу, запись в дневник.
- Дневник тяги с подсказками по триггерам и напоминание перед «опасным» часом.
- Срывы, цели накоплений, достижения, челленджи, итоги недели с карточкой для шаринга.
- Здоровье: таймлайн изменений в организме, шаги и пульс покоя из Apple Health / Health Connect.
- Режим «Помогаю близкому бросить» (калькулятор и советы).
- Виджет на Android, локальные напоминания.
- Языки: русский, казахский, английский. По умолчанию язык системы,
  сменить можно в Настройки → Язык.

## Разработка

```sh
flutter pub get
flutter analyze
flutter test                                        # unit- и widget-тесты
flutter test integration_test -d <устройство>       # smoke-тест на симуляторе/телефоне
flutter run
```

Структура: `lib/app` (сессия, запуск), `lib/core` (UI-кит, тема, сервисы),
`lib/features/<фича>` (`data` / `domain` / `presentation`), `lib/l10n` (строки
в `.arb`; после правки `.arb` выполнить `flutter gen-l10n`).
Тесты: `test/` (быстрые, без устройства), `integration_test/` (на настоящих
плагинах; системные диалоги разрешений он не нажимает).

## Флаги сборки

| Флаг | Назначение |
|---|---|
| `--dart-define=PRIVACY_URL=https://nu2su1tan.github.io/nosmoke/privacy-policy` | Ссылка на политику конфиденциальности (обязательна для сторов) |
| `--dart-define=FIREBASE=true` | Включить Firebase Analytics (см. `docs/analytics.md`) |

## Релиз

Чек-лист перед публикацией:

1. Поднять `version` в `pubspec.yaml` (имя + номер сборки: `1.0.0+3` → номер всегда растёт, в сторах он должен быть уникальным).
2. Политика конфиденциальности публикуется GitHub Pages из `docs/`: https://nu2su1tan.github.io/nosmoke/privacy-policy — этот адрес передавать в `PRIVACY_URL`. Ответы для анкет приватности — `docs/store-privacy.md`.
3. Тексты для сторов — `docs/store-listing.md`.
4. Перед отправкой: `flutter analyze`, `flutter test` и smoke-тест на устройстве; вручную проверить
   запросы разрешений (Health, уведомления), звонок другу и шаринг.

### Android

Создать ключ загрузки (один раз, хранить в надёжном месте, не в git):

```sh
keytool -genkey -v -keystore ~/nosmoke-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Файл `android/key.properties` (в `.gitignore`):

```properties
storeFile=/Users/<you>/nosmoke-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Сборка:

```sh
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols \
  --dart-define=FIREBASE=true --dart-define=PRIVACY_URL=https://nu2su1tan.github.io/nosmoke/privacy-policy
```

Без `key.properties` сборка подписывается debug-ключом, и Google Play её не примет.
В Play Console заполнить декларацию Health Connect (чтение шагов и пульса покоя).

### iOS

В Xcode у App ID `kz.nosmoke.app` должна быть включена возможность HealthKit
(entitlements уже в `ios/Runner/Runner.entitlements`).

```sh
flutter build ipa --release --obfuscate --split-debug-info=build/symbols \
  --dart-define=FIREBASE=true --dart-define=PRIVACY_URL=https://nu2su1tan.github.io/nosmoke/privacy-policy
```

Загрузить `build/ios/ipa/*.ipa` через Transporter или Xcode Organizer.
