#!/bin/sh
theme=$HOME/.config/rice/current/launcher.rasi
[ -r "$theme" ] || theme=$HOME/.config/veil/launcher.rasi
exec rofi -show drun -theme "$theme"
