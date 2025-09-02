#!/bin/bash

PROCESS_NAME="test"
LOG_FILE="/var/log/monitoring.log"
URL="https://test.com/monitoring/test/api"


STATE_FILE="/var/run/${PROCESS_NAME}_last_pid"

PID=$(pgrep -x "$PROCESS_NAME")

if [[ -z "$PID" ]]; then
    exit 0
fi

if [[ -f "$STATE_FILE" ]]; then
    LAST_PID=$(cat "$STATE_FILE")
    if [[ "$LAST_PID" != "$PID" ]]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') $PROCESS_NAME was restarted (PID $LAST_PID -> $PID)" >> "$LOG_FILE"
    fi
fi

echo "$PID" > "$STATE_FILE"

STATUS_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$URL")

if [[ "$STATUS_CODE" != "200" ]]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') $URL returned status code $STATUS_CODE" >> "$LOG_FILE"
fi