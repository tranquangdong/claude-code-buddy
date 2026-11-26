#!/bin/bash
# claude-code-buddy — hook cho Claude Code (macOS).
#   hook.sh start : khi gửi lệnh  -> sau working_delay_seconds mà Claude chưa xong thì hiện animation "đang làm"
#   hook.sh stop  : khi Claude xong -> tắt animation "đang làm"; nếu việc kéo dài >= done_min_seconds
#                   thì hiện animation "xong việc"
# Mọi tuỳ chỉnh nằm trong ~/.claude-buddy/config.json
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CFG="$ROOT/config.json"
PLAYER="$ROOT/bin/buddy-player"
T="${TMPDIR:-/tmp}"
WPID="$T/claude-buddy-working.pid"
DPID="$T/claude-buddy-done.pid"
TS="$T/claude-buddy.start"

cfg() {
  local v
  v=$(/usr/bin/plutil -extract "$1" raw -o - "$CFG" 2>/dev/null)
  echo "${v:-$2}"
}
killf() { [ -f "$1" ] && kill "$(cat "$1")" 2>/dev/null; rm -f "$1"; }

play() {  # play <animation> <delay> <loop:true|false> <pidfile>
  local anim="$ROOT/animations/$1"
  [ -d "$anim" ] || return 0
  local o=(--size "$(cfg size 360)" --position "$(cfg position bottom-right)")
  [ "$(cfg mute false)" = "true" ] && o+=(--mute)
  [ "$3" = "true" ] && o+=(--loop)
  ( sleep "$2"; exec "$PLAYER" "$anim" "${o[@]}" ) </dev/null >/dev/null 2>&1 &
  echo $! > "$4"
  disown
}

case "$1" in
  start)
    killf "$WPID"; killf "$DPID"
    date +%s > "$TS"
    W=$(cfg working_animation robot-working)
    [ "$W" != "none" ] && play "$W" "$(cfg working_delay_seconds 20)" "$(cfg loop_working false)" "$WPID"
    ;;
  stop)
    killf "$WPID"
    if [ -f "$TS" ]; then
      EL=$(( $(date +%s) - $(cat "$TS") ))
      rm -f "$TS"
      D=$(cfg done_animation robot-done)
      if [ "$D" != "none" ] && [ "$EL" -ge "$(cfg done_min_seconds 20)" ]; then
        play "$D" 0 false "$DPID"
      fi
    fi
    ;;
  test-working) play "$(cfg working_animation robot-working)" 0 false "$WPID" ;;
  test-done)    play "$(cfg done_animation robot-done)" 0 false "$DPID" ;;
esac
exit 0
