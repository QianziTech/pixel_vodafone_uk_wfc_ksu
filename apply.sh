#!/system/bin/sh

MODDIR=${0%/*}
STATE_FILE="$MODDIR/state"
DEX_FILE="$MODDIR/wfcctl.dex"

find_vodafone_subid() {
    content query \
        --uri content://telephony/siminfo \
        --projection _id \
        --where "carrier_id=28" 2>/dev/null |
        sed -n 's/.*_id=\([0-9][0-9]*\).*/\1/p' |
        head -n 1
}

find_vodafone_slotid() {
    content query \
        --uri content://telephony/siminfo \
        --projection sim_id \
        --where "carrier_id=28" 2>/dev/null |
        sed -n 's/.*sim_id=\(-*[0-9][0-9]*\).*/\1/p' |
        head -n 1
}

set_runtime_wfc() {
    operation="$1"
    subid="$(find_vodafone_subid)"
    if [ -z "$subid" ]; then
        echo "Vodafone UK carrierId=28 subscription not found"
        return 1
    fi
    CLASSPATH="$DEX_FILE" app_process /system/bin WfcCtl "$subid" "$operation"
}

set_vendor_policy() {
    operation="$1"
    subid="$(find_vodafone_subid)"
    slotid="$(find_vodafone_slotid)"
    if [ -z "$subid" ] || [ -z "$slotid" ] || [ "$slotid" -lt 0 ]; then
        echo "Active Vodafone UK carrierId=28 subscription not found"
        return 1
    fi
    CLASSPATH="$DEX_FILE" app_process /system/bin WfcCtl \
        "$subid" "$operation" "$slotid"
}

enable_fix() {
    echo enabled > "$STATE_FILE"
    set_vendor_policy vendor-enable || return 1
    set_runtime_wfc enable || return 1
    echo "Vodafone UK WFC fix: ENABLED"
}

disable_fix() {
    echo disabled > "$STATE_FILE"
    set_vendor_policy vendor-stock || return 1
    set_runtime_wfc disable || return 1
    echo "Vodafone UK WFC fix: STOCK"
}

case "$1" in
    enable)
        enable_fix
        ;;
    disable)
        disable_fix
        ;;
    status)
        if [ -f "$STATE_FILE" ] && grep -q '^enabled$' "$STATE_FILE"; then
            echo "Vodafone UK WFC fix: ENABLED"
        else
            echo "Vodafone UK WFC fix: STOCK"
        fi
        set_runtime_wfc status
        ;;
    *)
        echo "usage: $0 {enable|disable|status}"
        exit 2
        ;;
esac
