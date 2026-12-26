#!/system/bin/sh
MODDIR=${0%/*}

# Late-loaded KernelSU may still see bootstrap APEX mounts.
art=/apex/com.android.art/lib64/libnativeloader.so
if [ -x /data/adb/ksu/bin/busybox ] &&
    [ "$(getprop ro.build.version.sdk)" -ge 30 ] && [ ! -r "$art" ]; then
    attempt=0
    while [ ! -r "/proc/1/root$art" ] && [ "$attempt" -lt 90 ]; do
        sleep 1
        attempt=$((attempt + 1))
    done
    [ -r "/proc/1/root$art" ] || exit 1
    exec /system/bin/nsenter -t 1 -m -- "$MODDIR/bin/sui_supervisor" "$MODDIR"
fi

exec "$MODDIR/bin/sui_supervisor" "$MODDIR"
