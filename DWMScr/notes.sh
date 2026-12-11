#!/bin/bash
# notes.sh — dmenu-based notes manager for dwm
NOTESDIR="$HOME/mynotes"
mkdir -p "$NOTESDIR"

# ── Hellwal colors ────────────────────────────────────────────────────────────
. "$HOME/.cache/hellwal/colors.sh"

# ── Appearance ────────────────────────────────────────────────────────────────
dmenu_args=(
    -fn "Iosevka Nerd Font:size=15"
    -nb "$color3"
    -nf "$foreground"
    -sb "$color15"
    -sf "$color0"
    -o  "120"
    #-l  10
    #-bw 2
    #-bc "$color3"
)

list_notes() {
    ls "$NOTESDIR"/*.md 2>/dev/null | xargs -I{} basename {} .md
}

new_note() {
    name=$(printf "" | dmenu "${dmenu_args[@]}" -l 10  -c -p "  New note name:")
    [ -z "$name" ] && return
    st -e $EDITOR "$NOTESDIR/$name.md"
}

view_note() {
    note=$(list_notes | dmenu "${dmenu_args[@]}" -l 10  -c -p "  View note:")
    [ -z "$note" ] && return
    st -e $EDITOR "$NOTESDIR/$note.md"
}

delete_note() {
    note=$(list_notes | dmenu "${dmenu_args[@]}" -l 10 -c -p "  Delete note:")
    [ -z "$note" ] && return
    confirm=$(printf "No\nYes" | dmenu "${dmenu_args[@]}" -l 2 -p "  Delete '$note'?")
    [ "$confirm" = "Yes" ] && rm "$NOTESDIR/$note.md"
}

while true; do
    count=$(list_notes | wc -l)
    choice=$(printf "  New note\n  View / Edit\n  Delete" | dmenu "${dmenu_args[@]}" -l 10 -c -p "  Notes ($count):")
    case "$choice" in
        *"New note"*)  new_note ;;
        *"View"*)      view_note ;;
        *"Delete"*)    delete_note ;;
        *)             break ;;
    esac
done
