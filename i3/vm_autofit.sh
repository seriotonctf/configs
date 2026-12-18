#!/bin/sh
# Apply VMware's new display size whenever the window is resized (i3 has no DE to do it),
# and redraw the wallpaper so it fills the new size (fullscreen, window resize).
pkill -f 'udevadm monitor --udev --subsystem-match=drm' 2>/dev/null
pkill -f 'xev -root -event randr' 2>/dev/null

# Redraw the wallpaper on every screen size change.
xev -root -event randr | while read -r line; do
  case "$line" in RRScreenChangeNotify*) sh "$HOME/.fehbg" ;; esac
done &

OUT=$(xrandr | awk '/ connected/{print $1; exit}')
xrandr --output "$OUT" --auto
udevadm monitor --udev --subsystem-match=drm | while read -r line; do
  case "$line" in *change*) xrandr --output "$OUT" --auto ;; esac
done
