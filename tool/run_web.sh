#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$ROOT_DIR/.env"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Arquivo .env não encontrado. Copie .env.example para .env e preencha os valores."
  exit 1
fi

set -a
# shellcheck disable=SC1090
source "$ENV_FILE"
set +a

cd "$ROOT_DIR"
exec flutter run -d chrome --web-port 8080 \
  --dart-define="GEMINI_API_KEY=${GEMINI_API_KEY:-}" \
  --dart-define="GEMINI_MODEL=${GEMINI_MODEL:-gemini-3.5-flash-lite}" \
  --dart-define="ROUTE_GATEWAY_URL=${ROUTE_GATEWAY_URL:-}" \
  --dart-define="STRAVA_CLIENT_ID=${STRAVA_CLIENT_ID:-}" \
  --dart-define="STRAVA_CLIENT_SECRET=${STRAVA_CLIENT_SECRET:-}" \
  --dart-define="STRAVA_REDIRECT_URI=${STRAVA_REDIRECT_URI:-http://localhost:8080/oauth/strava/callback}"
