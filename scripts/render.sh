#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$ROOT_DIR/.env"

if [ ! -f "$ENV_FILE" ]; then
  echo "Файл .env не найден. Скопируйте .env.example в .env и заполните значения." >&2
  exit 1
fi

set -a
# shellcheck disable=SC1090
source "$ENV_FILE"
set +a

VARS='${SIP_BIND_PORT} ${SIP_EXT_HARDPHONE} ${SIP_SECRET_HARDPHONE} ${SIP_EXT_SOFTPHONE} ${SIP_SECRET_SOFTPHONE} ${DONGLE_NAME} ${DONGLE_AUDIO_DEV} ${DONGLE_DATA_DEV} ${INCOMING_TARGET_EXT} ${CALL_RECORDINGS_DIR} ${FILEBROWSER_PORT} ${PROMETHEUS_PORT} ${GRAFANA_PORT} ${GRAFANA_ADMIN_USER} ${GRAFANA_ADMIN_PASSWORD} ${GRAFANA_ROOT_URL} ${CADVISOR_PORT}'

envsubst "$VARS" < "$ROOT_DIR/asterisk/pjsip.conf.tmpl" > "$ROOT_DIR/asterisk/pjsip.conf"
envsubst "$VARS" < "$ROOT_DIR/monitoring/docker-compose.yml.tmpl" > "$ROOT_DIR/monitoring/docker-compose.yml"

echo "Конфиги успешно собраны из .env"
