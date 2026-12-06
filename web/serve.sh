#!/bin/sh
# Sitio local de DatherX — http://127.0.0.1:8080
#   ./serve.sh          arranca (o dice dónde está)
#   ./serve.sh stop     detiene
#   PORT=9000 ./serve.sh
set -eu
cd "$(dirname "$0")"

PORT="${PORT:-8080}"
PIDFILE=".serve.pid"
LOG="/tmp/opencode/datherx-web.log"
mkdir -p /tmp/opencode

case "${1:-start}" in
  start)
    if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
      echo "Ya corre: http://127.0.0.1:$PORT (pid $(cat "$PIDFILE"))"
      exit 0
    fi
    nohup python3 -m http.server "$PORT" --bind 127.0.0.1 >"$LOG" 2>&1 &
    echo $! > "$PIDFILE"
    sleep 1
    if kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
      echo "http://127.0.0.1:$PORT (pid $(cat "$PIDFILE")) · log: $LOG"
    else
      echo "No arrancó. Revisa $LOG" >&2
      rm -f "$PIDFILE"
      exit 1
    fi
    ;;
  stop)
    if [ -f "$PIDFILE" ]; then
      kill "$(cat "$PIDFILE")" 2>/dev/null || true
      rm -f "$PIDFILE"
      echo "Detenido."
    else
      echo "No estaba corriendo."
    fi
    ;;
  *)
    echo "Uso: $0 [start|stop]" >&2
    exit 1
    ;;
esac
