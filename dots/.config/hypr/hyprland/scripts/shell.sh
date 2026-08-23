#!/bin/bash

set -euo pipefail

CONFIG_NAME="${LUNAR_SHELL_CONFIG:-lunar}"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/lunar"
LOG_FILE="$STATE_DIR/quickshell.log"
PID_FILE="$STATE_DIR/quickshell.pid"
LOCK_FILE="$STATE_DIR/quickshell.lock"

mkdir -p "$STATE_DIR"

exec {lock_fd}>"$LOCK_FILE"
flock "$lock_fd"

echo "== stopping =="

old_pid=""
if [[ -f "$PID_FILE" ]]; then
	old_pid="$(cat "$PID_FILE" 2>/dev/null || true)"
fi

if [[ -n "$old_pid" ]] && kill -0 "$old_pid" 2>/dev/null; then
	echo "killing pid $old_pid"
	kill "$old_pid"

	for i in {1..25}; do
		if ! kill -0 "$old_pid" 2>/dev/null; then
			echo "pid $old_pid exited"
			break
		fi
		sleep 0.2
	done

	if kill -0 "$old_pid" 2>/dev/null; then
		echo "pid $old_pid still alive, forcing"
		kill -9 "$old_pid" 2>/dev/null || true
	fi
else
	echo "no tracked pid alive"
fi

rm -f "$PID_FILE"
sleep 0.3

echo "== starting =="

qs -c "$CONFIG_NAME" >>"$LOG_FILE" 2>&1 &
new_pid=$!
disown "$new_pid" || true
echo "$new_pid" >"$PID_FILE"

echo "new pid: $new_pid"

sleep 1

if kill -0 "$new_pid" 2>/dev/null; then
	echo "== running =="
else
	echo "== died immediately, check $LOG_FILE =="
fi