#!/usr/bin/env bash
# Screenshot helper: copies to clipboard and saves to ~/Pictures/Screenshots.
# Usage: screenshot.sh [region|window]
# Bound to Print (region) and SUPER+Print (window) in hyprland.lua.
set -uo pipefail

MODE="${1:-region}"
DIR="$HOME/Pictures/Screenshots"
mkdir -p "$DIR"
FILE="$DIR/$(date +'%Y-%m-%d_%H-%M-%S').png"

case "$MODE" in
    region)
        # slurp exits non-zero when the selection is cancelled (Esc / right-click),
        # in which case we bail out quietly rather than notifying about a failure.
        GEOM=$(slurp -d \
            -b "#181820cc" \
            -c "#89b4faff" \
            -s "#89b4fa20" \
            -w 2 \
            -F "JetBrainsMono Nerd Font") || exit 0
        ;;
    window)
        GEOM=$(hyprctl activewindow -j | jq -er 'select(.at and .size) | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"') || {
            notify-send -a Screenshot -u low "Screenshot skipped" "No active window to capture"
            exit 0
        }
        ;;
    *)
        notify-send -a Screenshot -u critical "Screenshot failed" "Unknown mode: $MODE"
        exit 1
        ;;
esac

[ -z "$GEOM" ] && exit 0

if grim -g "$GEOM" "$FILE"; then
    wl-copy < "$FILE"
    notify-send -a Screenshot -i "$FILE" \
        "Screenshot captured" "Copied to clipboard · $(basename "$FILE")"
else
    notify-send -a Screenshot -u critical "Screenshot failed" "grim could not capture the $MODE"
fi
