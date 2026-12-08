# Сервер NoSmoke на Oracle Cloud (бесплатно)

Итог: сервер с ИИ-коучем на бесплатном тарифе Oracle Cloud Always Free, HTTPS
без покупки домена (адрес вида `https://1-2-3-4.sslip.io`), коуч на бесплатном
ключе Gemini. Займёт около 30 минут.

## 1. Ключ Gemini

Откройте https://aistudio.google.com/apikey → **Create API key**. Сохраните ключ:
он понадобится в шаге 5. Никому его не пересылайте.

## 2. Аккаунт Oracle Cloud

1. https://www.oracle.com/cloud/free/ → **Start for free**.
2. **Home Region** выбирается один раз и навсегда: бесплатные ресурсы есть только
   в нём. Подойдёт, например, Germany Central (Frankfurt).
3. Карта нужна для проверки личности, деньги не списываются, пока вы
   пользуетесь только ресурсами с пометкой **Always Free**.

## 3. Сервер

**Compute → Instances → Create instance**:

- **Image:** Canonical Ubuntu 24.04.
- **Shape:** Ampere → `VM.Standard.A1.Flex`, 1 OCPU и 6 GB памяти (с пометкой
  Always Free eligible). Если пишет «Out of capacity», смените зону в
  **Placement** (AD-1, AD-2, AD-3), попробуйте позже или выберите
  `VM.Standard.E2.1.Micro` — серверу хватит и его (скрипт сам добавит подкачку).
- **Add SSH keys:** Generate a key pair → **Save private key** (файл `.key`).
- **Create**. Через пару минут появится **Public IP address** — запишите его.

## 4. Открыть порты 80 и 443

**Networking → Virtual cloud networks →** ваша сеть **→ Subnets →** подсеть
**→ Security Lists → Default Security List → Add Ingress Rules**:

| Source CIDR | IP Protocol | Destination Port |
|---|---|---|
| `0.0.0.0/0` | TCP | `80` |
| `0.0.0.0/0` | TCP | `443` |

Порт 80 нужен, чтобы выпустить HTTPS-сертификат.

## 5. Установка

На Mac, в папке проекта `nosmoke` (замените путь к ключу и IP):

```sh
chmod 600 ~/Downloads/ssh-key.key
scp -i ~/Downloads/ssh-key.key -r server ubuntu@IP:~/
ssh -i ~/Downloads/ssh-key.key ubuntu@IP
```

На сервере:

```sh
cd server
sudo bash deploy/setup.sh
```

Скрипт попросит ключ Gemini (ввод не виден — это нормально), установит Dart,
соберёт сервер, настроит автозапуск, HTTPS (Caddy) и порты. В конце он напечатает
адрес сервера, например `https://1-2-3-4.sslip.io`.

Проверка с Mac через минуту:

```sh
curl https://1-2-3-4.sslip.io/health      # {"ok":true}
```

## 6. Сборка приложения

Добавьте адрес к обычной команде сборки:

```sh
flutter build ipa ... --dart-define=SERVER_URL=https://1-2-3-4.sslip.io
```

Приложение подключится само, на главном экране появится «ИИ-коуч».

## Обслуживание

- **Обновить сервер:** снова `scp ... server ...` и `sudo bash deploy/setup.sh`.
  Ключ и данные сохраняются.
- **Логи:** `sudo journalctl -u nosmoke -f`.
- **Сменить ключ:** `sudo nano /etc/nosmoke/env`, затем
  `sudo systemctl restart nosmoke`.
- **Резервная копия** (учётные записи, лента, близкие):
  `sudo cp /var/lib/nosmoke/data.json ~/backup.json`, затем скачать на Mac:
  `scp -i ~/Downloads/ssh-key.key ubuntu@IP:~/backup.json .`
- **Простой.** Oracle может остановить бесплатный сервер, который долго почти не
  нагружен. Если это случится, его можно запустить снова в консоли
  (Instances → Start). Совсем избежать этого можно, переведя аккаунт на
  Pay As You Go: ресурсы Always Free остаются бесплатными, но тогда поставьте
  бюджет с уведомлением (Billing → Budgets), чтобы случайно ничего не оплатить.
