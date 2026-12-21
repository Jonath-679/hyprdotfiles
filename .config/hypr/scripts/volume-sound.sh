#!/usr/bin/env bash
# Reproduce un sonido al cambiar volumen/mute del sink por defecto.
# Correr en segundo plano (autostart de Hyprland).

set -u

SOUND="${VOLUME_SOUND:-$HOME/.sounds/audio-volume-change.oga}"
MIN_GAP_MS="${VOLUME_SOUND_MIN_GAP_MS:-100}"

exec 8>"${XDG_RUNTIME_DIR:-/tmp}/volume-sound.instance.lock"
flock -n 8 || exit 0

command -v pactl >/dev/null 2>&1 || exit 0
command -v wpctl >/dev/null 2>&1 || exit 0
command -v pw-play >/dev/null 2>&1 || exit 0

last_state=""
last_play_ms=0
mon_pid=""

cleanup() {
  [ -n "${mon_pid:-}" ] && kill "$mon_pid" 2>/dev/null || true
}
trap cleanup EXIT
trap 'exit 0' TERM INT

get_state() {
  wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || true
}

play_sound() {
  [ -r "$SOUND" ] || return 0
  local now
  now=$(date +%s%3N 2>/dev/null) || return 0
  if [ $((now - last_play_ms)) -lt "$MIN_GAP_MS" ] 2>/dev/null; then
    return 0
  fi
  last_play_ms=$now
  pw-play "$SOUND" >/dev/null 2>&1 &
}

start_monitor() {
  exec 3< <(exec stdbuf -oL pactl subscribe 2>/dev/null)
  mon_pid=$!
}

# Estado base inicial (sin reproducir sonido por el valor actual)
last_state=$(get_state)
for _ in $(seq 1 20); do
  [ -n "$last_state" ] && break
  sleep 0.5
  last_state=$(get_state)
done

start_monitor

while :; do
  if IFS= read -r -t 5 event <&3; then
    case $event in
      *"on sink "*) ;;
      *) continue ;;
    esac

    state=$(get_state)
    [ -z "$state" ] && continue
    if [ -z "$last_state" ]; then
      last_state=$state
      continue
    fi
    [ "$state" = "$last_state" ] && continue

    last_state=$state
    play_sound
  else
    rc=$?
    # timeout (rc>128) = seguir esperando; EOF/error = reiniciar monitor
    if [ "$rc" -le 128 ]; then
      exec 3<&- 2>/dev/null || true
      [ -n "$mon_pid" ] && wait "$mon_pid" 2>/dev/null || true
      mon_pid=""
      sleep 1
      start_monitor
    fi
  fi
done

