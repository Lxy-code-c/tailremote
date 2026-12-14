#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
PORT="${PORT:-3299}"
BIN=./tailremote
[ -x "$BIN" ] || BIN=./dist/tailremote-linux-amd64
"$BIN" -addr "127.0.0.1:$PORT" -store "$(mktemp -d)/state.json" >/tmp/tailremote-smoke.log 2>&1 &
PID=$!
trap 'kill $PID 2>/dev/null || true' EXIT
for i in $(seq 1 30); do
  if curl -fsS "http://127.0.0.1:$PORT/api/health" 2>/dev/null | grep -q '"ok":true'; then break; fi
  sleep 0.3
  [ "$i" = 30 ] && { echo "health timeout"; cat /tmp/tailremote-smoke.log; exit 1; }
done
CODE=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/api/overview")
echo "health ok; overview HTTP $CODE (503 表示本机没有 tailscaled，符合预期)"
[ "$CODE" = "200" ] || [ "$CODE" = "503" ]
