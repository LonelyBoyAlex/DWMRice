#!/bin/sh

# Requires: iw or iwgetid
#ssid=$(iwgetid -r 2>/dev/null)

ssid=$(iw dev 2>/dev/null | sed -n 's/^\s*ssid //p' | head -n 1)

if [ -z "$ssid" ]; then
  echo "   disconnected "
else
  echo " 󰤨  $ssid "
fi
