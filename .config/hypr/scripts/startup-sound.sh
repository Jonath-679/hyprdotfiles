#!/usr/bin/env bash
# Fija el volumen inicial y reproduce el sonido de inicio de sesión.

set -u

SOUND="${STARTUP_SOUND:-$HOME/.sounds/desktop-login.oga}"
DELAY="${STARTUP_SOUND_DELAY:-3}"
VOLUME="${STARTUP_VOLUME:-50%}"

# Espera a que el sink por defecto esté listo
for _ in $(seq 1 40); do
  wpctl get-volume @DEFAULT_AUDIO_SINK@ >/dev/null 2>&1 && break
  sleep 0.25
done

# Fija volumen y reproduce cuanto antes
wpctl set-volume @DEFAULT_AUDIO_SINK@ "$VOLUME" >/dev/null 2>&1 || true
sleep "$DELAY"
pw-play "$SOUND" >/dev/null 2>&1 &
sound_pid=$!

# Reaplica volumen para ganarle a la restauración tardía de WirePlumber
for _ in $(seq 1 10); do
  wpctl set-volume @DEFAULT_AUDIO_SINK@ "$VOLUME" >/dev/null 2>&1 || true
  sleep 0.5
done

wait "$sound_pid" 2>/dev/null || true

