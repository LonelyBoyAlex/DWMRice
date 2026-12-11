#!/usr/bin/env bash

PICOM_DIR="$HOME/.config/picom"

[[ -d "$PICOM_DIR" ]] || exit 1

# Load Hellwal colors
. "$HOME/.cache/hellwal/colors.sh"

# dmenu theme
DMENU_FONT="Iosevka Nerd Font:size=14"
DMENU_BG="$color3"
DMENU_FG="$foreground"
DMENU_SEL_BG="$color15"
DMENU_SEL_FG="$color0"
#DMENU_ALPHA="120"

dmenu_args=(
    -fn "$DMENU_FONT"
    -nb "$DMENU_BG"
    -nf "$DMENU_FG"
    -sb "$DMENU_SEL_BG"
    -sf "$DMENU_SEL_FG"
#    -o "$DMENU_ALPHA"
)

CONFIG=$(
    find "$PICOM_DIR" -maxdepth 1 -type f -name '*.conf' \
        -printf '%f\n' |
    sort |
    dmenu "${dmenu_args[@]}" -l 15 -c -p "Picom Preset"
)

[[ -z "$CONFIG" ]] && exit 0

killall picom 2>/dev/null
sleep 0.2

picom --config "$PICOM_DIR/$CONFIG" >/dev/null 2>&1 &
disown
