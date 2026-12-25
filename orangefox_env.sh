# OrangeFox R11.x (fox_11.0) build variables for LAVA Z3 UP 2 (k62v1_64_bsp / mt6765)
# Source this file before running `lunch twrp_Z3_UP_2-eng`

export FOX_BUILD_DEVICE="Z3_UP_2"
export TARGET_ARCH="arm64"

# Device partitioning (A/B Virtual A/B, Recovery-as-Boot, no recovery partition)
export FOX_AB_DEVICE=1
export FOX_VIRTUAL_AB_DEVICE=1
export FOX_VANILLA_BUILD=1
export FOX_RECOVERY_BOOT_PARTITION="/dev/block/platform/bootdevice/by-name/boot"
export FOX_RECOVERY_SYSTEM_PARTITION="/dev/block/mapper/system"
export FOX_RECOVERY_VENDOR_PARTITION="/dev/block/mapper/vendor"
export OF_DYNAMIC_FULL_SIZE=4294967296

# Kernel & Crypto (stock V01 Linux 4.19.127, gzip ramdisk only, TrustKernel KM 4.0)
export OF_FORCE_PREBUILT_KERNEL=1
export OF_DEFAULT_KEYMASTER_VERSION=4.0
export OF_FBE_METADATA_MOUNT_IGNORE=1

# Display (720x1600, 20:9 IPS LCD, waterdrop notch)
export OF_SCREEN_H=2400
export OF_STATUS_H=80
export OF_STATUS_INDENT_LEFT=48
export OF_STATUS_INDENT_RIGHT=48
export OF_CLOCK_POS=1
export OF_HIDE_NOTCH=1
export OF_ALLOW_DISABLE_NAVBAR=0
export OF_USE_LOCKSCREEN_BUTTON=1
export OF_FLASHLIGHT_ENABLE=0

# Non-Xiaomi / A/B cleanup
export OF_DISABLE_MIUI_SPECIFIC_FEATURES=1
export OF_NO_ADDITIONAL_MIUI_PROPS_CHECK=1
export OF_NO_TREBLE_COMPATIBILITY_CHECK=1
export OF_DONT_KEEP_LOG_HISTORY=1
export OF_DISABLE_UPDATEZIP=1
export FOX_DISABLE_UPDATEZIP=1
export OF_QUICK_BACKUP_LIST="/boot;/data;/nvram;/nvdata;/persist;"

# Size reduction (critical: 32 MB boot partition and CONFIG_RD_GZIP=y only)
export FOX_DELETE_AROMAFM=1
export FOX_DELETE_MAGISK_ADDON=1
export FOX_DELETE_INITD_ADDON=1
export FOX_REMOVE_BASH=1
export FOX_REMOVE_AAPT=1
export FOX_REMOVE_ZIP_BINARY=1
export FOX_EXCLUDE_NANO_EDITOR=1
export FOX_DRASTIC_SIZE_REDUCTION=1
export FOX_EXTREME_SIZE_REDUCTION=1

# Maintainer tag
export OF_MAINTAINER="mohduzairnaim"
export FOX_VARIANT="V01"
