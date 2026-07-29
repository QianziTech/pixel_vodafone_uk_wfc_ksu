#!/system/bin/sh

MODDIR=${0%/*}

while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 2
done

if [ ! -f "$MODDIR/state" ]; then
    echo enabled > "$MODDIR/state"
fi

# Re-apply only when Shannon QNS starts or restarts. The override is intentionally
# in-memory, so disabling this module and rebooting always returns to stock.
last_pid=""
while true; do
    current_pid="$(pidof com.shannon.qualifiednetworksservice)"
    if [ -n "$current_pid" ] && [ "$current_pid" != "$last_pid" ]; then
        if grep -q '^enabled$' "$MODDIR/state"; then
            sh "$MODDIR/apply.sh" enable && last_pid="$current_pid"
        else
            sh "$MODDIR/apply.sh" disable && last_pid="$current_pid"
        fi
    fi
    sleep 15
done
