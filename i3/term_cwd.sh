#!/usr/bin/env bash
# Open Alacritty in the working directory of the focused terminal.
# If the focused window is an Alacritty, use the cwd of its shell
# (the direct child of that alacritty process); otherwise fall back to $HOME.
# Bound to $mod+Return in ~/.config/i3/config.

dir=$HOME
wid=$(xdotool getactivewindow 2>/dev/null)

if [[ -n $wid ]] && xprop -id "$wid" WM_CLASS 2>/dev/null | grep -qi alacritty; then
  pid=$(xdotool getwindowpid "$wid" 2>/dev/null)
  if [[ -n $pid ]]; then
    shell=$(pgrep -P "$pid" | head -n1)
    cwd=$(readlink "/proc/${shell:-$pid}/cwd" 2>/dev/null)
    [[ -n $cwd && -d $cwd ]] && dir=$cwd
  fi
fi

exec alacritty --working-directory "$dir"
