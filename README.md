# NoSmoke

Помощник, чтобы бросить курить: счётчик дней без сигарет, SOS при тяге,
дневник, таймлайн здоровья, достижения. iOS и Android, языки: ru, kk, en.

## Разработка

```sh
flutter pub get
flutter test
flutter run
```

Сервер сообщества — в `server/` (см. `server/README.md`).

## Флаги сборки

| Флаг | Назначение |
|---|---|
| `--dart-define=PRIVACY_URL=https://nu2su1tan.github.io/nosmoke/privacy-policy` | Ссылка на политику конфиденциальности (обязательна для сторов) |
| `--dart-define=TERMS_URL=https://…` | Условия использования (по умолчанию — стандартный EULA Apple) |
| `--dart-define=FIREBASE=true` | Включить Firebase Analytics (см. `docs/analytics.md`) |
| `--dart-define=COMMUNITY=true` | Включить ленту и близких (нужен сервер) |
| `--dart-define=PAYWALL=true` | Включить платную подписку (сначала создать подписки в сторах, см. «Релиз») |

## Релиз

Чек-лист перед публикацией:

1. Поднять `version` в `pubspec.yaml` (`1.0.0+1` → имя + номер сборки; номер всегда растёт).
2. Политика конфиденциальности публикуется GitHub Pages из `docs/`: https://nu2su1tan.github.io/nosmoke/privacy-policy — этот адрес передавать в `PRIVACY_URL`. Ответы для анкет приватности — `docs/store-privacy.md`.
3. Создать подписки `nosmoke_premium_monthly` и `nosmoke_premium_yearly` в App Store Connect и Google Play Console.
4. Тексты для сторов — `docs/store-listing.md`.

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
(entitlements уже в `ios/Runner/Runner.entitlements`) и In-App Purchase.

Расширения iOS:

- **Виджеты, Live Activity SOS, Пункт управления** — цель `NoSmokeWidget`
  (`kz.nosmoke.app.NoSmokeWidget`). Приложение и виджет делят App Group
  `group.kz.nosmoke.app`: при первом открытии проекта в Xcode войдите в
  аккаунт разработчика, автоматическая подпись создаст группу и App ID сама.
- **Siri и «Команды»** — «Хочу курить в NoSmoke» открывает SOS
  (`ios/Shared/OpenSosIntent.swift`), настройки не нужны.
- **Apple Watch** — цель `NoSmokeWatch` (`kz.nosmoke.app.watchkitapp`). Пока не
  встроена в сборку iPhone, потому что без платформы watchOS Xcode не соберёт
  проект. Установите её (Xcode → Settings → Components, около 4 ГБ) и выполните
  `ruby ios/NoSmokeWatch/embed_watch.rb`.

```sh
flutter build ipa --release --obfuscate --split-debug-info=build/symbols \
  --dart-define=FIREBASE=true --dart-define=PRIVACY_URL=https://nu2su1tan.github.io/nosmoke/privacy-policy
```

Загрузить `build/ios/ipa/*.ipa` через Transporter или Xcode Organizer.
