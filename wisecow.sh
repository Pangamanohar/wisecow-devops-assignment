#!/usr/bin/env bash
set -Eeuo pipefail

SRVPORT="${SRVPORT:-4499}"
RSPFILE="/tmp/wisecow-response"
trap 'rm -f "$RSPFILE"' EXIT
rm -f "$RSPFILE"
mkfifo "$RSPFILE"

command -v cowsay >/dev/null 2>&1 || { echo "cowsay is required" >&2; exit 1; }
command -v fortune >/dev/null 2>&1 || { echo "fortune is required" >&2; exit 1; }
command -v nc >/dev/null 2>&1 || { echo "netcat is required" >&2; exit 1; }

echo "Wisecow listening on port ${SRVPORT}"
while true; do
  # Respond to one HTTP request at a time.
  { read -r request || true; printf 'HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nConnection: close\r\n\r\n<pre>'; cowsay "$(fortune)"; printf '</pre>\r\n'; } \
    | nc -l -p "$SRVPORT" -q 1 || true
done
