#!/usr/bin/env bash
# Recover a keyboard that stopped working inside i3.
# Click the keyboard icon on the bar (the mouse still works when this happens).
# 1. Leave any i3 binding mode (resize).
i3-msg -q mode default

# 2. Close apps that grab the whole keyboard while open.
pkill -x rofi
pkill -x i3-nagbar
pkill -x flameshot

# 3. Release modifiers VMware may have left pressed after switching to the host.
xdotool keyup Super_L Super_R Alt_L Alt_R Control_L Control_R Shift_L Shift_R ISO_Level3_Shift 2>/dev/null

# 4. Reload the keyboard layout with the current settings.
q=$(setxkbmap -query)
get() { printf '%s\n' "$q" | awk -v k="$1:" '$1 == k {print $2}'; }
args=(-layout "$(get layout)")
[ -n "$(get variant)" ] && args+=(-variant "$(get variant)")
[ -n "$(get options)" ] && args+=(-option "" -option "$(get options)")
setxkbmap "${args[@]}"

notify-send -t 2500 "Keyboard reset"
