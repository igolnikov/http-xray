#!/bin/sh
set -e

XRAY_CONFIG="${XRAY_CONFIG:-/etc/xray/config.json}"

if [ ! -f "$XRAY_CONFIG" ]; then
  echo "Xray config not found: $XRAY_CONFIG" >&2
  exit 1
fi

/usr/local/bin/xray run -config "$XRAY_CONFIG" &
XRAY_PID=$!

cleanup() {
  kill "$XRAY_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

exec /usr/local/bin/3proxy /etc/3proxy/3proxy.cfg
