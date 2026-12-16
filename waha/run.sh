#!/bin/sh
# Wraps upstream /entrypoint.sh: generates per-install secrets, locks WAHA down, then execs upstream.
set -eu

SECRETS=/share/waha
mkdir -p "$SECRETS"
chmod 700 "$SECRETS"

gen() { node -e "process.stdout.write(require('crypto').randomBytes(32).toString('hex'))"; }
[ -s "$SECRETS/api_key" ]  || { gen > "$SECRETS/api_key";  chmod 600 "$SECRETS/api_key"; }
[ -s "$SECRETS/webhook_id" ] || { printf 'waha_%s\n' "$(gen)" > "$SECRETS/webhook_id"; chmod 600 "$SECRETS/webhook_id"; }

# Tell HA where to reach us on the internal hassio network (hostname includes the repo hash).
printf '{"url":"http://%s:3000","session":"default"}\n' "$(hostname)" > "$SECRETS/endpoint.json"
chmod 600 "$SECRETS/endpoint.json"

opt() { node -e "process.stdout.write(String(require('/data/options.json')['$1']||'$2'))"; }
LOG_LEVEL=$(opt log_level info)
HA_URL=$(opt ha_url http://homeassistant:8123)

export WAHA_API_KEY="$(cat "$SECRETS/api_key")"
export WHATSAPP_DEFAULT_ENGINE=GOWS
export WAHA_LOG_LEVEL="$LOG_LEVEL"
export WAHA_DASHBOARD_ENABLED=false
export WHATSAPP_SWAGGER_ENABLED=false
export WAHA_LOCAL_STORE_BASE_DIR=/data/.sessions
export WHATSAPP_START_SESSION=default
export WAHA_CLIENT_DEVICE_NAME="Home Assistant"
# Never print the linking QR to the add-on log; link with a pairing code instead.
export WAHA_PRINT_QR=false
export TZ=Europe/Copenhagen
# Upstream sets a 16 GB heap; this is a Raspberry Pi 4.
export NODE_OPTIONS="--max-old-space-size=512 --network-family-autoselection-attempt-timeout=2000"

# Incoming events -> HA webhook. The random webhook id is the capability; HA accepts it locally only.
export WHATSAPP_HOOK_URL="${HA_URL%/}/api/webhook/$(cat "$SECRETS/webhook_id")"
export WHATSAPP_HOOK_EVENTS="message,session.status"

exec /entrypoint.sh
