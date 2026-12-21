#!/usr/bin/env bash
# Avisos de batería baja y de conexión/desconexión del cargador
# Escucha eventos udev (power_supply) con respaldo periódico
# muestra notificaciones con notify-send y reproduce sonidos desde ~/.sounds/.
#
# Uso:
#   battery-sound.sh          -> vigila batería y cargador en bucle
#   battery-sound.sh --test   -> lanza todos los avisos de prueba

set -u

SOUND_DIR="${BATTERY_SOUND_DIR:-$HOME/.sounds}"
SOUND_LOW="$SOUND_DIR/battery-low.oga"
SOUND_PLUG="$SOUND_DIR/power-plug.oga"
SOUND_UNPLUG="$SOUND_DIR/power-unplug.oga"

ICON_BAT20="${BATTERY_ICON_20:-battery-low-symbolic}"
ICON_BAT10="${BATTERY_ICON_10:-battery-caution-symbolic}"
ICON_BAT5="${BATTERY_ICON_5:-battery-empty-symbolic}"
ICON_PLUG="${BATTERY_ICON_PLUG:-battery-full-charging-symbolic}"
ICON_UNPLUG="${BATTERY_ICON_UNPLUG:-battery-good-symbolic}"

VOLUME="${BATTERY_VOLUME:-1.5}"
POLL="${BATTERY_POLL:-10}"          # segundos máximos sin eventos antes de revisar
THRESHOLDS=(5 10 20)                # % de aviso, de más grave a menos

log() { printf '%s %s\n' "$(date '+%F %T')" "$*"; }

# Lee un archivo de /sys sin lanzar subprocesos (cat)
read_sys() {  # read_sys <ruta> <variable>
  local _val=""
  [ -r "$1" ] || return 1
  IFS= read -r _val < "$1" 2>/dev/null || [ -n "$_val" ] || return 1
  printf -v "$2" '%s' "$_val"
}

notify() {  # notify <urgencia> <título> <cuerpo> [icono]
  local urgency=$1 title=$2 body=$3 icon=${4:-}
  local args=(-u "$urgency" -a "Batería")
  [ -n "$icon" ] && args+=(-i "$icon")
  if command -v notify-send >/dev/null 2>&1; then
    notify-send "${args[@]}" "$title" "$body" >/dev/null 2>&1 \
      || log "notify-send falló"
  fi
}

play() {  # play <archivo>
  local file=$1
  if command -v pw-play >/dev/null 2>&1; then
    pw-play --volume="$VOLUME" "$file" >/dev/null 2>&1 || log "pw-play falló: $file"
  elif command -v paplay >/dev/null 2>&1; then
    paplay --volume=65536 "$file" >/dev/null 2>&1 || log "paplay falló: $file"
  fi
}

# Localiza la batería con mayor capacidad (por si hay varias)
find_battery_dir() {
  local d cap best="" best_cap=-1
  for d in /sys/class/power_supply/BAT*; do
    read_sys "$d/capacity" cap || continue
    if [ "$cap" -gt "$best_cap" ] 2>/dev/null; then
      best=$d
      best_cap=$cap
    fi
  done
  bat_dir=$best
}

# Asigna a <var>: 1 = conectado, 0 = desconectado, "" = desconocido
read_ac_state() {  # read_ac_state <variable>
  local f online found=0
  for f in /sys/class/power_supply/*/online; do
    [ -r "$f" ] || continue
    found=1
    read_sys "$f" online || continue
    if [ "$online" = "1" ]; then
      printf -v "$1" '1'
      return 0
    fi
  done
  if [ "$found" = 1 ]; then
    printf -v "$1" '0'
  else
    printf -v "$1" ''
  fi
}

low_battery_notify() {  # low_battery_notify <pct> <umbral>
  local pct=$1 th=$2 urgency=normal title="Batería baja" icon
  case $th in
    5)  urgency=critical; title="Batería crítica"; icon=$ICON_BAT5 ;;
    10) icon=$ICON_BAT10 ;;
    *)  icon=$ICON_BAT20 ;;
  esac
  notify "$urgency" "$title" "${pct}% Conecta el cargador" "$icon"
  play "$SOUND_LOW"
  log "aviso de batería: ${pct}% (umbral ${th}%)"
}

charger_notify() {  # charger_notify <1|0> [pct]
  local connected=$1 pct=${2:-?}
  if [ "$connected" = "1" ]; then
    notify normal "Cargador conectado" "" "$ICON_PLUG"
    play "$SOUND_PLUG"
    log "cargador conectado (${pct}%)"
  else
    notify normal "Cargador desconectado" "" "$ICON_UNPLUG"
    play "$SOUND_UNPLUG"
    log "cargador desconectado (${pct}%)"
  fi
}

if [ "${1:-}" = "--test" ]; then
  low_battery_notify 20 20
  sleep 2
  low_battery_notify 10 10
  sleep 2
  low_battery_notify 5 5
  sleep 2
  charger_notify 1 100
  sleep 2
  charger_notify 0 100
  exit 0
fi

bat_dir=""
last_ac=""
last_warn=999
mon_pid=""

cleanup() {
  [ -n "${mon_pid:-}" ] && kill "$mon_pid" 2>/dev/null || true
}
trap cleanup EXIT
trap 'exit 0' TERM INT

start_monitor() {
  if command -v udevadm >/dev/null 2>&1; then
    exec 3< <(exec stdbuf -oL udevadm monitor --udev --subsystem-match=power_supply 2>/dev/null)
    mon_pid=$!
    return 0
  fi
  return 1
}

check_state() {
  local pct="" status="" ac="" th

  if [ -z "$bat_dir" ] || [ ! -r "$bat_dir/capacity" ]; then
    find_battery_dir
  fi
  if [ -n "$bat_dir" ]; then
    read_sys "$bat_dir/capacity" pct || pct=""
    read_sys "$bat_dir/status" status || status=""
  fi

  read_ac_state ac
  # Sin fuente AC detectable, se deduce del estado de la batería
  if [ -z "$ac" ]; then
    case ${status:-} in
      Discharging)                  ac=0 ;;
      Charging|Full|"Not charging") ac=1 ;;
    esac
  fi

  # Conexión/desconexión del cargador
  if [ -n "$ac" ] && [ -n "$last_ac" ] && [ "$ac" != "$last_ac" ]; then
    charger_notify "$ac" "${pct:-?}"
  fi
  [ -n "$ac" ] && last_ac=$ac

  # Umbrales de batería (solo durante la descarga)
  if [ "$ac" = "1" ] || [ "${status:-}" != "Discharging" ]; then
    last_warn=999
  elif [ -n "$pct" ]; then
    for th in "${THRESHOLDS[@]}"; do
      if [ "$pct" -le "$th" ] && [ "$last_warn" -gt "$th" ]; then
        low_battery_notify "$pct" "$th"
        last_warn=$th
        break
      fi
    done
  fi
}

# Estado inicial solo se registra, no dispara notificación de cargador
read_ac_state last_ac
start_monitor || true

while :; do
  check_state

  if [ -n "$mon_pid" ]; then
    if read -r -t "$POLL" _ <&3; then
      # Drena líneas del mismo evento para no disparar comprobaciones duplicadas
      while read -r -t 0.05 _ <&3; do :; done
    else
      rc=$?
      # rc=1 indica EOF (udevadm terminó); reabre tras una pausa
      if [ "$rc" -eq 1 ]; then
        exec 3<&-
        wait "$mon_pid" 2>/dev/null || true
        mon_pid=""
        sleep 2
        start_monitor || true
      fi
    fi
  else
    sleep "$POLL"
  fi
done

