# Аналитика (Firebase)

Код готов. Чтобы события пошли в ваш Firebase, нужно один раз привязать проект.
Пока этого не сделано, приложение работает как раньше и ничего не отправляет:
Firebase включается только флагом сборки.

## Подключение

1. Создайте проект в Firebase Console и включите Google Analytics.
2. Установите CLI и привяжите проект (создаст `lib/firebase_options.dart`,
   `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`):

   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
3. Соберите с флагом:

   ```
   flutter run --dart-define=FIREBASE=true
   flutter build ipa --dart-define=FIREBASE=true
   flutter build appbundle --dart-define=FIREBASE=true
   ```
4. Проверка: Firebase Console → Analytics → DebugView
   (`adb shell setprop debug.firebase.analytics.app <package>` на Android,
   `-FIRDebugEnabled` в схеме Xcode на iOS).

## Что отправляется

Только названия событий и технические параметры, без имён, текстов, дневника,
сумм и данных о здоровье:

| Событие | Параметры | Зачем |
| --- | --- | --- |
| `onboarding_step` | `step` (0–6) | на каком шаге уходят: 0 приветствие, 1 привычка, 2 цена, 3 причина, 4 триггеры, 5 способ, 6 итог |
| `onboarding_done` | `reminders` (0/1) | сколько дошли и включили напоминания |
| `helper_opened`, `helper_shared` | нет | работает ли режим «Помогаю близкому» |
| `sos_opened` | нет | пользуются ли SOS |
| `sos_result` | `result` (`overcame` / `relapsed`) | помогает ли SOS |
| `share_card` | `kind`: нет — карточка прогресса, `weekly` — итоги недели | делятся ли картинкой прогресса и итогов недели |
| `app_error` | `type`: класс ошибки, `at`: место в коде (без текста ошибки), не больше 10 за запуск | падает ли приложение у людей и где |

Воронка онбординга: `onboarding_step` 0 → 6 → `onboarding_done`. До декабря 2026 шагов было 0–5 (причина и триггеры были одним шагом 3).
Удержание Firebase считает сам (по `first_open` и `session_start`).

## Согласие пользователя

- В ЕС, ЕЭЗ, Великобритании и Швейцарии сбор по умолчанию выключен. Включить его
  можно в Настройки → Конфиденциальность. В остальных странах по умолчанию включён,
  и его так же можно выключить.
- Выбор хранится отдельно от профиля и не стирается при «Начать заново».
- Переключатель показывается только в сборках с Firebase.

## Перед публикацией

- Рекламный ID на Android отключён (`AndroidManifest.xml`: разрешение `AD_ID`
  удалено, `google_analytics_adid_collection_enabled=false`). В Play Console в
  декларации Advertising ID отвечайте «Нет».
- Нужна политика конфиденциальности со ссылкой в сторах. Укажите, что собирается
  анонимная статистика использования (идентификатор приложения/устройства Firebase).
- В App Store Connect заполните «App Privacy»: Usage Data → Product Interaction
  (не связано с личностью). В Google Play, раздел Data safety: App activity.
- Добавьте события в `Ev` (`lib/core/services/analytics_service.dart`) и вызывайте
  `session.services.analytics.log(...)`. Не передавайте тексты пользователя.
