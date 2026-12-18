#!/usr/bin/env bash
# Launch polybar on every connected monitor.
# The lock keeps two overlapping launches from leaving two bars behind.

CONFIG="$HOME/.config/polybar/config.ini"
# Veil themes may provide a complete bar layout.
if [[ -r "$HOME/.config/rice/current/bar.ini" ]]; then
  CONFIG="$HOME/.config/rice/current/bar.ini"
fi

exec 9>"${XDG_RUNTIME_DIR:-/tmp}/polybar-launch.lock"
flock 9

pkill -u "$UID" -x polybar
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

if command -v xrandr >/dev/null 2>&1; then
  for m in $(xrandr --query | awk '/ connected/{print $1}'); do
    MONITOR="$m" polybar --reload main --config="$CONFIG" >/dev/null 2>&1 9>&- &
  done
else
  polybar --reload main --config="$CONFIG" >/dev/null 2>&1 9>&- &
fi
