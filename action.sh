#!/system/bin/sh

MODDIR=${0%/*}

if [ -f "$MODDIR/state" ] && grep -q '^disabled$' "$MODDIR/state"; then
    sh "$MODDIR/apply.sh" enable
else
    sh "$MODDIR/apply.sh" disable
fi

