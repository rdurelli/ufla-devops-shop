#!/usr/bin/env bash
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
  echo "Execute como root: sudo bash scripts/deploy.sh" >&2
  exit 1
fi

SRC_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR=/opt/ufla-shop
ENV_FILE=/etc/ufla-shop.env

for cmd in python3 systemctl nginx openssl curl; do
  command -v "$cmd" >/dev/null || { echo "Comando ausente: $cmd. Instale as dependências do README." >&2; exit 1; }
done

id ufla-shop >/dev/null 2>&1 || useradd --system --home-dir "$APP_DIR" --shell /usr/sbin/nologin ufla-shop
install -d -o ufla-shop -g ufla-shop "$APP_DIR"
cp -a "$SRC_DIR/app" "$APP_DIR/"
cp -a "$SRC_DIR/static" "$APP_DIR/"
install -m 0644 "$SRC_DIR/requirements.txt" "$APP_DIR/requirements.txt"
install -d -m 0755 "$APP_DIR/scripts"
install -m 0755 "$SRC_DIR/scripts/backup.sh" "$APP_DIR/scripts/backup.sh"
chown -R ufla-shop:ufla-shop "$APP_DIR"

if [[ ! -f /etc/ufla-shop.env.example ]]; then
  install -m 0600 "$SRC_DIR/config/ufla-shop.env.example" /etc/ufla-shop.env.example
fi
if [[ ! -f "$ENV_FILE" ]]; then
  install -m 0600 /etc/ufla-shop.env.example "$ENV_FILE"
  echo "Criei $ENV_FILE a partir do exemplo. Configure DATABASE_URL e REDIS_URL e rode novamente." >&2
  exit 1
fi
chmod 0600 "$ENV_FILE"
grep -q '^DATABASE_URL=postgresql://' "$ENV_FILE" || { echo "Configure DATABASE_URL em $ENV_FILE" >&2; exit 1; }
grep -q '^REDIS_URL=redis://' "$ENV_FILE" || { echo "Configure REDIS_URL em $ENV_FILE" >&2; exit 1; }

python3 -m venv "$APP_DIR/.venv"
"$APP_DIR/.venv/bin/pip" install --disable-pip-version-check -r "$APP_DIR/requirements.txt"

install -m 0644 "$SRC_DIR/systemd/ufla-shop.service" /etc/systemd/system/ufla-shop.service
install -m 0644 "$SRC_DIR/systemd/ufla-shop-backup.service" /etc/systemd/system/ufla-shop-backup.service
install -m 0644 "$SRC_DIR/systemd/ufla-shop-backup.timer" /etc/systemd/system/ufla-shop-backup.timer

install -d -m 0755 /etc/ssl/certs /etc/ssl/private
if [[ ! -s /etc/ssl/certs/ufla-shop.crt || ! -s /etc/ssl/private/ufla-shop.key ]]; then
  openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/ssl/private/ufla-shop.key \
    -out /etc/ssl/certs/ufla-shop.crt \
    -subj '/CN=localhost' \
    -addext 'subjectAltName=DNS:localhost,IP:127.0.0.1'
  chmod 0600 /etc/ssl/private/ufla-shop.key
  chmod 0644 /etc/ssl/certs/ufla-shop.crt
fi
install -m 0644 "$SRC_DIR/nginx/loja.conf" /etc/nginx/sites-available/ufla-shop
ln -sfn /etc/nginx/sites-available/ufla-shop /etc/nginx/sites-enabled/ufla-shop
if [[ -L /etc/nginx/sites-enabled/default ]]; then rm /etc/nginx/sites-enabled/default; fi

systemctl daemon-reload
systemctl enable postgresql redis-server nginx
systemctl restart postgresql redis-server
systemctl enable ufla-shop.service
systemctl restart ufla-shop.service
systemctl enable --now ufla-shop-backup.timer
nginx -t
systemctl restart nginx

for attempt in {1..10}; do
  if curl --fail --silent --show-error http://127.0.0.1:8000/ready; then
    echo
echo "Deploy concluído; /ready respondeu com sucesso."
    exit 0
  fi
  echo "Aguardando /ready ($attempt/10)..." >&2
  sleep 1
done
echo "Healthcheck falhou após 10 tentativas." >&2
exit 1
