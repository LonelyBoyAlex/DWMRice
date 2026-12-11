#!/usr/bin/env bash
# wallsel.sh — fzf wallpaper picker with sixel preview (st + chafa)
# Deps: fzf, chafa, feh, hellwal, xrdb
# Usage: wallsel.sh [dir]   default dir: ~/Downloads/dwmwalls

WALLDIR="${1:-${WALLDIR:-$HOME/Downloads/dwmwalls}}"
SCRIPT="$(realpath "$0")"
TMPSCR="$(mktemp -d /tmp/wallsel.XXXXXX)"
trap 'rm -rf "$TMPSCR"' EXIT

# ── helpers ───────────────────────────────────────────────────────────────────

_apply() {
    local img="$1"
    [ -f "$img" ] || return 1
    feh --no-fehbg --bg-fill "$img"
    if command -v hellwal >/dev/null 2>&1; then
        hellwal -i "$img"
        xrdb -merge ~/.Xresources 2>/dev/null
    fi
}

export WALLDIR TMPSCR SCRIPT
export -f _apply

# ── sub-command dispatch ──────────────────────────────────────────────────────

case "${1:-}" in
    --preview)
        img="$2"
        [ -f "$img" ] || exit 1
        chafa \
            --format=sixels \
            --size="${FZF_PREVIEW_COLUMNS:-80}x${FZF_PREVIEW_LINES:-24}" \
            --stretch \
            "$img"
        exit ;;

    --apply)
        _apply "$2"
        exit ;;

    --exif)
        if command -v exiftool >/dev/null 2>&1; then
            exiftool "$2"
        else
            file "$2" && identify "$2" 2>/dev/null
        fi | less
        exit ;;

    # -- commented out actions (uncomment to re-enable) --

    # --bw)
    #     out="$TMPSCR/$(basename "$2").bw.jpg"
    #     convert "$2" -colorspace Gray "$out" && _apply "$out"
    #     exit ;;

    # --delete)
    #     read -r -p "Delete '$(basename "$2")'? [y/N] " yn
    #     [[ "$yn" =~ ^[Yy]$ ]] && rm -f "$2" && echo "  deleted."
    #     exit ;;

    # --gimp)
    #     gimp "$2" &
    #     exit ;;

    # --flip-h)
    #     out="$TMPSCR/$(basename "$2").fh.jpg"
    #     convert "$2" -flop "$out" && _apply "$out"
    #     exit ;;

    # --flip-v)
    #     out="$TMPSCR/$(basename "$2").fv.jpg"
    #     convert "$2" -flip "$out" && _apply "$out"
    #     exit ;;

    # --border-blk)
    #     out="$TMPSCR/$(basename "$2").blk.jpg"
    #     convert "$2" -bordercolor black -border 40 "$out" && _apply "$out"
    #     exit ;;

    # --border-wht)
    #     out="$TMPSCR/$(basename "$2").wht.jpg"
    #     convert "$2" -bordercolor white -border 40 "$out" && _apply "$out"
    #     exit ;;
esac

# ── fzf ───────────────────────────────────────────────────────────────────────

HEADER="[CTRL: e·EXIF    ENTER·APPLY]"

find "$WALLDIR" -maxdepth 3 -type f \( \
    -iname '*.jpg' -o -iname '*.jpeg' \
    -o -iname '*.png' -o -iname '*.webp' \) \
  | sort \
  | fzf \
      --ansi \
      --no-sort \
      --prompt="  " \
      --pointer="▌" \
      --header="$HEADER" \
      --preview="$SCRIPT --preview {}" \
      --preview-window="right:55%:border-left" \
      --bind "enter:execute-silent($SCRIPT --apply {})" \
      --bind "ctrl-e:execute($SCRIPT --exif {})" \
      # --bind "ctrl-b:execute($SCRIPT --bw {})+refresh-preview" \
      # --bind "ctrl-d:execute($SCRIPT --delete {})+reload(find '$WALLDIR' -maxdepth 3 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort)" \
      # --bind "ctrl-g:execute-silent($SCRIPT --gimp {})" \
      # --bind "ctrl-f:execute($SCRIPT --flip-h {})+refresh-preview" \
      # --bind "ctrl-v:execute($SCRIPT --flip-v {})+refresh-preview" \
      # --bind "ctrl-l:execute($SCRIPT --border-blk {})+refresh-preview" \
      # --bind "ctrl-h:execute($SCRIPT --border-wht {})+refresh-preview" \
      # --bind "ctrl-j:reload(find '$WALLDIR' -maxdepth 3 -type f \( -iname '*.jpg' -o -iname '*.jpeg' \) | sort)" \
      # --bind "ctrl-p:reload(find '$WALLDIR' -maxdepth 3 -type f -iname '*.png' | sort)" \
      # --bind "ctrl-a:reload(find '$WALLDIR' -maxdepth 3 -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) | sort)" \
  | xargs -r "$SCRIPT" --apply
