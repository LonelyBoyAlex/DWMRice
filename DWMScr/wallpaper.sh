#!/bin/bash

WALLDIR="$HOME/Downloads/dwmwalls"
CURRENTWALL="$HOME/DWMScr/currentwall.txt"

if [ ! -d "$WALLDIR" ]; then
  echo "Wallpaper directory not found: $WALLDIR"
  exit 1
fi

apply_theme() {
  local wall="$1"

  # Set wallpaper
  feh --bg-fill "$wall"

  # Save current wall
  echo -n "$wall" > "$CURRENTWALL"

  # Generate color palette
  hellwal -i "$wall"

  # Load colors into xrdb
  xrdb -merge "$HOME/.cache/hellwal/colors.Xresources"

  # Reload st instances live
  killall -USR1 st 2>/dev/null

  # Restart dwm to apply new colors
  xdotool key super+ctrl+shift+q

  # Reload dwmblocks
  killall dwmblocks
  sleep 0.25
  dwmblocks &
  sleep 0.25
  kill -USR1 $(pidof dwmblocks) 2>/dev/null

  # Update lockscreen in background (slow operation, do last)
  #betterlockscreen -u "$wall" --fx blur &
}

if [ "$1" = "choose" ]; then
  # Pull in current hellwal colors for the menu
  . "$HOME/.cache/hellwal/colors.sh"

  DMENU_FONT="Iosevka Nerd Font:size=14"
  DMENU_BG="$color3"
  DMENU_FG="$foreground"
  DMENU_SEL_BG="$color15"
  DMENU_SEL_FG="$color0"
  DMENU_ALPHA="120"

  dmenu_args=(
    -fn "$DMENU_FONT"
    -nb "$DMENU_BG"
    -nf "$DMENU_FG"
    -sb "$DMENU_SEL_BG"
    -sf "$DMENU_SEL_FG"
    -o  "$DMENU_ALPHA"
  )

  chosen=$(ls "$WALLDIR" | dmenu "${dmenu_args[@]}" -c -l 15 -p "  Wallpaper:")
  [ -z "$chosen" ] && exit 0
  apply_theme "$WALLDIR/$chosen"
else
  walls=("$WALLDIR"/*)
  count=${#walls[@]}
  if [ "$count" -eq 0 ]; then
    echo "No wallpapers found in $WALLDIR"
    exit 1
  fi
  random="${walls[RANDOM % count]}"
  apply_theme "$random"
fi

cp $(cat ~/DWMScr/currentwall.txt) ~/.cache/betterlockscreen/current/lock_resize.png
  #xdotool key super+u
