#!/usr/bin/env bash

if pgrep -x ags > /dev/null; then
    pkill -x ags
    pkill -x gjs
    sleep 0.3
fi

cd "$HOME/.config/ags" || exit 1
ags run &
