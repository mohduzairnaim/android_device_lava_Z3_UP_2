#!/system/bin/sh
export PATH=/sbin:/system/bin
export LD_LIBRARY_PATH=/system/lib64:/vendor/lib64:/vendor/lib64/hw

LOG=/tmp/prep_tk.log
echo "[prep_tk] start" > "$LOG"

SLOT=$(getprop ro.boot.slot_suffix)
SYS_DEV=""
i=0
while [ $i -lt 200 ]; do
    for cand in "/dev/block/mapper/system${SLOT}" "/dev/block/mapper/system"; do
        if [ -e "$cand" ]; then
            SYS_DEV="$cand"
            break
        fi
    done
    [ -n "$SYS_DEV" ] && break
    sleep 0.1
    i=$((i + 1))
done
echo "[prep_tk] SYS_DEV=$SYS_DEV (i=$i)" >> "$LOG"

if [ -n "$SYS_DEV" ]; then
    mkdir -p /tmp/sys_probe
    if mount -o ro "$SYS_DEV" /tmp/sys_probe >> "$LOG" 2>&1; then
        BP=""
        if [ -f /tmp/sys_probe/system/build.prop ]; then
            BP=/tmp/sys_probe/system/build.prop
        elif [ -f /tmp/sys_probe/build.prop ]; then
            BP=/tmp/sys_probe/build.prop
        fi
        if [ -n "$BP" ]; then
            REL=$(grep '^ro.build.version.release=' "$BP" | head -n 1 | cut -d= -f2-)
            PATCH=$(grep '^ro.build.version.security_patch=' "$BP" | head -n 1 | cut -d= -f2-)
            echo "[prep_tk] BP=$BP REL=$REL PATCH=$PATCH" >> "$LOG"
            if [ -x /system/bin/resetprop ]; then
                if [ -n "$REL" ]; then
                    /system/bin/resetprop ro.build.version.release "$REL" >> "$LOG" 2>&1
                    /system/bin/resetprop ro.system.build.version.release "$REL" >> "$LOG" 2>&1
                    /system/bin/resetprop ro.product.build.version.release "$REL" >> "$LOG" 2>&1
                fi
                if [ -n "$PATCH" ]; then
                    /system/bin/resetprop ro.build.version.security_patch "$PATCH" >> "$LOG" 2>&1
                fi
            fi
        fi
        umount /tmp/sys_probe >> "$LOG" 2>&1
    fi
    rmdir /tmp/sys_probe 2>/dev/null
fi

echo "[prep_tk] starting keymaster" >> "$LOG"
setprop ctl.start vendor.keymaster-4-0-trustkernel
