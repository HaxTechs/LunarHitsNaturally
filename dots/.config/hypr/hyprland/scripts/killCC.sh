#!/usr/bin/env bash
STATE_FILE="/tmp/lunar-command-center.state"

if [[ -f "$STATE_FILE" ]] && grep -q '^open' "$STATE_FILE"; then
    qs -c lunar ipc call commandCenter close
else
    hyprctl dispatch "hl.dsp.window.close()"
fi