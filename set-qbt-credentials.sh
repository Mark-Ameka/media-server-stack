#!/usr/bin/env bash
#
# set-qbt-credentials.sh
#
# Automatically sets a fixed qBittorrent WebUI username/password by:
#   1. Extracting the auto-generated temporary password from the container logs
#   2. Logging in via the API with that temp password
#   3. Pushing your desired permanent username/password via setPreferences
#
# Usage:
#   ./set-qbt-credentials.sh
#
# Requires: docker, curl
# Run this AFTER the qbittorrent container has started (docker compose up -d qbittorrent)

set -euo pipefail

CONTAINER_NAME="qbittorrent"
QBT_HOST="http://localhost:${QBT_WEBUI_PORT:-8080}"
NEW_USERNAME="${NEW_QBT_USERNAME:-admin}"
NEW_PASSWORD="${NEW_QBT_PASSWORD:?Set NEW_QBT_PASSWORD env var before running, e.g. NEW_QBT_PASSWORD='MyStrongPass123!' ./set-qbt-credentials.sh}"

echo "Waiting for qBittorrent to print its temporary password..."
TEMP_PASSWORD=""
for i in $(seq 1 30); do
  TEMP_PASSWORD=$(docker logs "$CONTAINER_NAME" 2>&1 | grep -oP 'temporary password is provided for this session: \K\S+' | tail -n1 || true)
  if [[ -n "$TEMP_PASSWORD" ]]; then
    break
  fi
  sleep 1
done

if [[ -z "$TEMP_PASSWORD" ]]; then
  echo "Could not find a temporary password in the logs."
  echo "This usually means credentials were already changed previously (no temp password is issued after the first custom login)."
  echo "If this is a fresh container, check 'docker logs $CONTAINER_NAME' manually."
  exit 1
fi

echo "Found temporary password. Logging in..."
COOKIE_JAR=$(mktemp)

LOGIN_RESPONSE=$(curl -s -i -c "$COOKIE_JAR" \
  --data "username=admin&password=${TEMP_PASSWORD}" \
  "${QBT_HOST}/api/v2/auth/login")

STATUS_LINE=$(echo "$LOGIN_RESPONSE" | head -n1)

# Newer qBittorrent returns "204 No Content" with an empty body on success.
# Older versions returned "200 OK" with "Ok." in the body.
if ! echo "$STATUS_LINE" | grep -qE "204|200"; then
  echo "Login failed. Response:"
  echo "$LOGIN_RESPONSE"
  rm -f "$COOKIE_JAR"
  exit 1
fi

if ! grep -q "^set-cookie:" <<< "$LOGIN_RESPONSE"; then
  echo "Login response had a success status but no session cookie was set — something's off. Response:"
  echo "$LOGIN_RESPONSE"
  rm -f "$COOKIE_JAR"
  exit 1
fi

echo "Logged in. Setting new username/password..."

PREFS_JSON=$(printf '{"web_ui_username":"%s","web_ui_password":"%s"}' "$NEW_USERNAME" "$NEW_PASSWORD")

curl -s -b "$COOKIE_JAR" \
  --data-urlencode "json=${PREFS_JSON}" \
  "${QBT_HOST}/api/v2/app/setPreferences"

rm -f "$COOKIE_JAR"

echo ""
echo "Done. WebUI credentials set to username='${NEW_USERNAME}'."
echo "Log in at ${QBT_HOST} to confirm."