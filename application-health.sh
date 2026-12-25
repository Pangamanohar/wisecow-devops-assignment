#!/usr/bin/env bash
set -Eeuo pipefail

URL="${1:-http://127.0.0.1:4499/}"
TIMEOUT="${TIMEOUT:-5}"

if ! command -v curl >/dev/null 2>&1; then
  echo "ERROR: curl is required" >&2
  exit 2
fi

if HTTP_CODE="$(curl --silent --show-error --output /dev/null \
    --write-out '%{http_code}' --max-time "$TIMEOUT" "$URL" 2>/dev/null)"; then
  if [[ "$HTTP_CODE" =~ ^2[0-9][0-9]$ ]]; then
    echo "UP: ${URL} returned HTTP ${HTTP_CODE}"
    exit 0
  fi
  echo "DOWN: ${URL} returned HTTP ${HTTP_CODE}"
else
  echo "DOWN: ${URL} did not respond within ${TIMEOUT}s"
fi
exit 1
