#!/bin/bash
#echo "1) DWM"
#echo "2) dwl"
##echo "2) Hyprland"
#printf "Session: "
#read -r choice
#
#case $choice in
    #1) exec startx ;;
    #2) exec $HOME/newdwl/scripts/startuptwm.sh;;
    ##2) exec start-hyprland ;;
    #*) echo "invalid"; exec $SHELL ;;
##esac

##-------------------------------------------------------------------------

# Check that fzf is installed before launching
if ! command -v fzf >/dev/null 2>&1; then
    echo "fzf is not installed. Falling back to shell."
    exec "$SHELL"
fi

# Format: "Label<TAB>Command" (tab-delimited so labels with spaces stay clean)
sessions=$(cat <<'EOF'
DWM	exec startx
dwl	exec "$HOME/newdwl/scripts/startuptwm.sh"
Shell	exec "$SHELL"
#Hyprland	exec start-hyprland
EOF
)

# Filter out commented lines, let user pick with arrow keys + Enter
selected=$(printf '%s\n' "$sessions" \
    | grep -v '^#' \
    | fzf --height=40% \
          --layout=reverse \
          --border \
          --prompt="Session > " \
          --no-info)

# If user pressed Esc or Ctrl+C (empty selection), drop to shell safely
if [[ -z "$selected" ]]; then
    echo "No session selected; dropping to shell."
    exec "$SHELL"
fi

# Extract the command after the tab and run it
cmd=$(printf '%s\n' "$selected" | cut -f2-)
eval "$cmd"
