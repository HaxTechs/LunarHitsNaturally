#!/usr/bin/env bash
for cmd in "$@"; do
    [[ -z "$cmd" ]] && continue
    eval "command -v ${cmd%% *}" >/dev/null 2>&1 || continue

    bin="${cmd%% *}"
    name="$(basename "$bin")"
    if command -v qs >/dev/null 2>&1; then
        qs -c lunar ipc call lunar.osd launch "$name" >/dev/null 2>&1 &
    fi

    eval "$cmd" &
    exit
done
