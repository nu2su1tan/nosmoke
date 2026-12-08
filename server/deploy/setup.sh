#!/usr/bin/env bash
# Устанавливает или обновляет сервер NoSmoke на Ubuntu (Oracle Cloud Always Free).
# Запуск из папки сервера:  sudo bash deploy/setup.sh
# Повторный запуск обновляет сервер; ключ и данные сохраняются.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

if [[ $EUID -ne 0 ]]; then
  echo "Запустите через sudo: sudo bash deploy/setup.sh" >&2
  exit 1
fi

SRC="$(cd "$(dirname "$0")/.." && pwd)"
APP=/opt/nosmoke
DATA=/var/lib/nosmoke
ENV_FILE=/etc/nosmoke/env
DART_DIR=/opt/dart-sdk

echo "== Пакеты"
apt-get update -y
apt-get install -y curl unzip gnupg debian-keyring debian-archive-keyring \
  apt-transport-https iptables-persistent

# На VM.Standard.E2.1.Micro всего 1 ГБ памяти: без подкачки сборка падает.
mem_kb="$(awk '/MemTotal/ {print $2}' /proc/meminfo)"
if (( mem_kb < 2000000 )) && ! swapon --show | grep -q /swapfile; then
  echo "== Подкачка 2 ГБ (мало памяти)"
  [[ -f /swapfile ]] || { fallocate -l 2G /swapfile && chmod 600 /swapfile && mkswap /swapfile; }
  swapon /swapfile
  grep -q '^/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

echo "== Dart SDK"
if [[ ! -x "$DART_DIR/bin/dart" ]]; then
  case "$(uname -m)" in
    aarch64|arm64) ARCH=arm64 ;;
    x86_64) ARCH=x64 ;;
    *) echo "Неизвестная архитектура $(uname -m)" >&2; exit 1 ;;
  esac
  tmp="$(mktemp -d)"
  curl -fsSL -o "$tmp/dart.zip" \
    "https://storage.googleapis.com/dart-archive/channels/stable/release/latest/sdk/dartsdk-linux-$ARCH-release.zip"
  unzip -q "$tmp/dart.zip" -d /opt
  rm -rf "$tmp"
fi
"$DART_DIR/bin/dart" --version

echo "== Сборка сервера"
build="$(mktemp -d)"
cp -r "$SRC/bin" "$SRC/lib" "$SRC/pubspec.yaml" "$SRC/pubspec.lock" "$build/"
(cd "$build" && "$DART_DIR/bin/dart" pub get && \
  "$DART_DIR/bin/dart" compile exe bin/server.dart -o server)
mkdir -p "$APP"
install -m 755 "$build/server" "$APP/server"
rm -rf "$build"

echo "== Пользователь и данные"
id nosmoke >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin nosmoke
mkdir -p "$DATA" /etc/nosmoke
chown nosmoke:nosmoke "$DATA"
chmod 700 "$DATA"

if [[ ! -f "$ENV_FILE" ]]; then
  read -r -s -p "Вставьте GEMINI_API_KEY (ввод не виден) и нажмите Enter: " KEY
  echo
  if [[ -z "$KEY" ]]; then echo "Ключ пустой" >&2; exit 1; fi
  umask 077
  cat > "$ENV_FILE" <<ENV
GEMINI_API_KEY=$KEY
PORT=8080
DATA_FILE=$DATA/data.json
ENV
fi
chmod 600 "$ENV_FILE"

echo "== Служба"
cat > /etc/systemd/system/nosmoke.service <<'UNIT'
[Unit]
Description=NoSmoke server
After=network-online.target
Wants=network-online.target

[Service]
User=nosmoke
EnvironmentFile=/etc/nosmoke/env
ExecStart=/opt/nosmoke/server
Restart=always
RestartSec=3
NoNewPrivileges=true
ProtectSystem=strict
ProtectHome=true
ReadWritePaths=/var/lib/nosmoke
PrivateTmp=true

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable nosmoke >/dev/null
systemctl restart nosmoke

echo "== Caddy (HTTPS)"
if ! command -v caddy >/dev/null; then
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' |
    gpg --dearmor --yes -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
  chmod o+r /usr/share/keyrings/caddy-stable-archive-keyring.gpg
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' \
    > /etc/apt/sources.list.d/caddy-stable.list
  chmod o+r /etc/apt/sources.list.d/caddy-stable.list
  apt-get update -y
  apt-get install -y caddy
fi

# Адрес: свой домен из DOMAIN или бесплатный вида 1-2-3-4.sslip.io.
if [[ -z "${DOMAIN:-}" ]]; then
  IP="$(curl -fsS https://api.ipify.org)"
  DOMAIN="${IP//./-}.sslip.io"
fi
cat > /etc/caddy/Caddyfile <<CADDY
$DOMAIN {
	reverse_proxy 127.0.0.1:8080
}
CADDY
systemctl reload caddy || systemctl restart caddy

echo "== Порты 80 и 443"
# В образах Ubuntu от Oracle входящие соединения закрыты правилом REJECT.
for port in 80 443; do
  iptables -C INPUT -p tcp --dport "$port" -m conntrack --ctstate NEW -j ACCEPT 2>/dev/null ||
    iptables -I INPUT -p tcp --dport "$port" -m conntrack --ctstate NEW -j ACCEPT
done
netfilter-persistent save >/dev/null

echo "== Проверка"
sleep 2
curl -fsS http://127.0.0.1:8080/health && echo
systemctl --no-pager --lines=3 status nosmoke | tail -n 3 || true
echo
echo "Готово. Адрес сервера: https://$DOMAIN"
echo "Сборка приложения: --dart-define=SERVER_URL=https://$DOMAIN"
echo "Проверка снаружи (через минуту, пока выпускается сертификат):"
echo "  curl https://$DOMAIN/health"
