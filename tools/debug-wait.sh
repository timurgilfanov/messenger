#!/bin/sh
set -eu

PACKAGE="${1:-timur.gilfanov.messenger}"
ACTIVITY="${2:-.ui.activity.MainActivity}"
PORT="${3:-8700}"

adb shell am force-stop "$PACKAGE"
adb shell am start -D -n "$PACKAGE/$ACTIVITY"

PID=""
for _ in 1 2 3 4 5 6 7 8 9 10; do
    PID=$(adb shell pidof "$PACKAGE" | tr -d '\r')
    [ -n "$PID" ] && break
    sleep 1
done
if [ -z "$PID" ]; then
    echo "App process $PACKAGE did not start" >&2
    exit 1
fi

adb forward --remove "tcp:$PORT" 2>/dev/null || true
adb forward "tcp:$PORT" "jdwp:$PID"
echo "App PID $PID is waiting for a debugger on localhost:$PORT"
