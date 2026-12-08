# Анкеты о приватности в сторах

Ответы для App Store Connect (App Privacy) и Google Play (Data safety).
Исходят из того, что сборка идёт с `FIREBASE=true`, а `COMMUNITY` и `PAYWALL`
выключены. Включите сообщество — анкеты нужно пересмотреть (на сервер уходят данные).
С сообществом и ИИ-коучем на сервер и в Google (Gemini API, бесплатный тариф)
уходят сообщения коуча: User Content → Other User Content, не для рекламы и не для
отслеживания, но Google может использовать их для улучшения своих продуктов —
укажите это в описании. Коуч скрыт в ЕЭЗ, Швейцарии, Великобритании и России.

Перед отправкой сверьтесь с актуальными страницами Google:
«Firebase — data disclosure for Apple's App Store» и «Google Play Data safety — Firebase».

## App Store Connect → App Privacy

**Собираете ли вы данные?** Да (только через Firebase Analytics).

| Тип данных | Связаны с личностью | Используются для трекинга | Цель |
|---|---|---|---|
| Identifiers → Device ID | Нет | Нет | Analytics |
| Usage Data → Product Interaction | Нет | Нет | Analytics |

Не отмечать:
- **Health & Fitness** — шаги и пульс читаются на устройстве и никуда не отправляются.
- **Purchases** — пока подписка выключена; с `PAYWALL=true` см. раздел ниже.
- **User Content** (дневник, голосовое послание себе), **Financial Info** (суммы) — хранятся только на устройстве.
- **Audio Data** — микрофон пишет послание в файл на устройстве, запись никуда не отправляется.

Privacy Policy URL: https://nu2su1tan.github.io/nosmoke/privacy-policy

## Google Play → Data safety

- Собирает или передаёт данные: **да**.
- Данные шифруются при передаче: **да** (Firebase работает по HTTPS).
- Пользователь может запросить удаление: **да** (почта в политике).

| Категория → тип | Собирается | Передаётся третьим лицам | Обязательно | Цель |
|---|---|---|---|---|
| App activity → App interactions | Да | Нет* | Необязательно (можно выключить в настройках) | Analytics |
| Device or other IDs | Да | Нет* | Необязательно | Analytics |

\* Передача обработчику (Google как процессор Firebase) по правилам Play не считается «передачей третьим лицам».

Не отмечать Health and fitness: данные Health Connect не покидают устройство.

### Health Connect

Play Console → App content → Health apps / Health Connect:
- READ_STEPS, READ_RESTING_HEART_RATE — показать изменения здоровья после отказа от курения.
- Данные не передаются, не используются для рекламы, хранятся только на устройстве.
- Ссылка на политику — та же.

## Если включена подписка (`PAYWALL=true`)

Статус подписки проверяет RevenueCat. Добавить к ответам выше (и сверить со
страницей RevenueCat «Apple App Privacy» / «Google Play Data Safety»):

**App Store Connect:**

| Тип данных | Связаны с личностью | Используются для трекинга | Цель |
|---|---|---|---|
| Purchases → Purchase History | Нет | Нет | App Functionality |
| Identifiers → User ID (случайный ID RevenueCat) | Нет | Нет | App Functionality |

Пункт «Purchases» в списке «Не отмечать» выше при этом больше не действует.

**Google Play:**

| Категория → тип | Собирается | Передаётся третьим лицам | Обязательно | Цель |
|---|---|---|---|---|
| Financial info → Purchase history | Да | Нет (RevenueCat — обработчик) | Да | App functionality |
| Device or other IDs | Да | Нет | Да | App functionality |

## Возрастной рейтинг

Политика указывает 18+. В анкетах рейтинга: тема — табак (обсуждение отказа),
без продажи и рекламы табака. В App Store выбрать возраст 18+ в Age Rating
или убрать «18+» из политики, если хотите рейтинг ниже — главное, чтобы совпадали.
