# TWRP 11 & OrangeFox 11 Device Tree — LAVA Z3 UP 2 (`Z3_UP_2` / `k62v1_64_bsp`)

> **Stable · Dual-Boot · Hardware-Verified**
> Built and verified against **`Lava_z3_up_stockRom.zip`** (`LAVA_Z3_UP_2b_SW_V01_HW_V2.0.0`, Android 11, security patch `2022-05-05`).
> Always back up your stock `boot.img` and `vbmeta.img` before flashing. See **[GUIDE.md](GUIDE.md)** for the full flashing, GSI/Magisk, troubleshooting, and build guide, or visit the **[XDA Forums thread](https://xdaforums.com/t/recovery-unofficial-11-mt6765-twrp-11-orangefox-11-for-lava-z3-up-2-dual-boot-fbev2-mtp-adb-fastbootd.4814756/)**.

## Stable Releases (V01)

| Recovery | Branch | Release | Direct Download | Payload / Free (32 MiB) | SHA-256 |
|---|---|---|---|---|---|
| **OrangeFox 11** | `fox_11.0` | [`orangefox11-V01-run-8`](https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2/releases/tag/orangefox11-V01-run-8) | [`boot.img`](https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2/releases/download/orangefox11-V01-run-8/boot.img) | `28.05 MiB` / `3.95 MiB` free | `436f4050e2e6a0e501c4266433267e260fb0bc357f60872b3fad5f83dde3566a` |
| **TWRP 11** | `main` | [`twrp11-V01-run-9`](https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2/releases/tag/twrp11-V01-run-9) | [`boot.img`](https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2/releases/download/twrp11-V01-run-9/boot.img) | `31.17 MiB` / `0.83 MiB` free | `81be395603397b282ce1d4c3f507944a1be484d5fced3c52f1042ba6c019074d` |

## What Works (Hardware-Verified on Both Builds)

- **Dual-Boot (Recovery-as-Boot on `boot_a`)** — Normal boot & **Reboot → System** open Android 11; **Power + Vol Up** & `adb reboot recovery` open recovery.
- **TrustKernel FBEv2 Decryption** — Internal Storage (`/sdcard`) decrypts cleanly on stock V01.
- **Simultaneous MTP + ADB** — `mtp,adb` (`f1=ffs.mtp`, `f2=ffs.adb`, `0x0E8D:0x201D`, `no_disconnect=1`) confirmed working live.
- **Display & Input** — Touch, waterdrop notch/clock alignment, dynamic backlight slider, and screen lock/wake.
- **Partitions & Tools** — Dynamic partitions (`super`), `fastbootd`, `lptools`, `boot@1.1-service`, `twrp.flags` (`/lava`, `/metadata`, `/misc`, `/mnt/vendor/persist`, `/nvram`, `/nvdata`), MicroSD & USB-OTG.
- **GSI & Magisk Safety** — Stock `first_stage_ramdisk/avb/{q,r,s}-gsi.avbpubkey`, static `e2fsck`, `Unmap_Super_Devices()` patch for missing `product_a`, `/sbin` + `magiskboot` present (Magisk `#9900` safe).

## Device Specifications

| Field | Value |
|---|---|
| Device / Product | `Z3_UP_2` / `Z3_UP_2b` (`LAVA Z3 UP 2`) |
| Board / Platform | `k62v1_64_bsp` / `mt6765` (`ro.hardware=mt6762`, 8x Cortex-A53) |
| Build Fingerprint | `LAVA/Z3_UP_2b/Z3_UP_2:11/RP1A.200720.011/56:user/release-keys` |
| Android Version | 11 (SDK 30, first API level 30, VNDK 30, patch `2022-05-05`) |
| Kernel | Linux `4.19.127` (`Image.gz`, clang 11.0.1, `CONFIG_RD_GZIP=y` only) |
| Boot Header | v2, page size `2048`, cmdline `bootopt=64S3,32N2,64N2 buildvariant=user` |
| Offsets | base `0x40000000`, kernel `0x00080000`, ramdisk `0x11b00000`, tags/dtb `0x07880000` |
| Boot Partition | `33554432` bytes (32 MiB), **A/B Virtual A/B**, **Recovery-as-Boot** (`no_recovery=true`) |
| Dynamic Partitions | `super` (`4294967296` bytes), group `main` (`4292870144` bytes): `system`, `vendor`, `product` |
| Metadata / Userdata | `md_udc` (`/metadata`), `userdata` (`ext4`, FBEv2 + metadata encryption) |
| TEE / Crypto | TrustKernel (`keymaster@4.0-service.trustkernel`, `gatekeeper.trustkernel.so`) |
| Touchscreen / Display | `goodix,touch`, 720x1600 IPS LCD (`ro.sf.lcd_density=320`, 60 Hz, waterdrop notch) |
| AVB | `SHA256_RSA2048`, rollback locations: recovery=1, vbmeta_system=2, boot=3, vbmeta_vendor=4 |

## Quick Flash

```powershell
adb reboot bootloader
# Only if AVB verification is not already disabled:
fastboot --disable-verity --disable-verification flash vbmeta vbmeta.img
fastboot flash boot_a boot.img
fastboot reboot
```

Restore stock Android anytime: `fastboot flash boot_a stock_boot.img && fastboot reboot`.
Full instructions, troubleshooting, GSI/Magisk notes, and verification commands are in **[GUIDE.md](GUIDE.md)**.

## Device Tree Structure

```text
.
├── .github/workflows/
│   ├── build_twrp.yml           # TWRP 11 CI build + patches + dual-boot AVB0 patcher
│   ├── build_orangefox.yml      # OrangeFox 11 CI build + patches + dual-boot AVB0 patcher
│   └── publish_release.yml      # Release publishing helper
├── prebuilt/
│   ├── kernel                   # Stock V01 Linux 4.19.127 Image.gz
│   └── dtb.img                  # Stock V01 DTB
├── recovery/root/
│   ├── first_stage_ramdisk/     # Stock AVB GSI pubkeys, static e2fsck, fstab.mt6762/65
│   ├── init.recovery.usb.rc     # Configfs ffs.adb/ffs.mtp (no_disconnect=1, mtp,adb, fallback)
│   ├── init.recovery.mt6762.rc  # TrustKernel stack, install_keyring, preloader_a/b symlinks
│   ├── init.recovery.mt6765.rc  # Same (platform symlink match)
│   ├── system/bin/              # mtk_plpath_utils, prep_tk_decrypt.sh
│   ├── system/etc/              # recovery.fstab, twrp.flags, ld.config.txt, vintf/manifest.xml
│   └── vendor/                  # teed, keymaster@4.0, gatekeeper@1.0, boot@1.1, TAs, libs
├── Android.mk
├── AndroidProducts.mk           # COMMON_LUNCH_CHOICES: twrp_Z3_UP_2-{user,userdebug,eng}
├── BoardConfig.mk
├── device.mk
├── orangefox_env.sh             # (fox_11.0 branch only)
├── system.prop
├── twrp_Z3_UP_2.mk
├── GUIDE.md
└── README.md
```

## Key Implementation Details

- Dual-boot `first_stage_ramdisk/avb/{q,r,s}-gsi.avbpubkey` and static `first_stage_ramdisk/system/bin/e2fsck`
- Post-build CI patcher strips `twrpfastboot=1` and duplicate `buildvariant=eng`, recomputes v2 header SHA-1 `id`, and aligns the salted `AVB0` footer to 4096 bytes
- `recovery/root/init.recovery.usb.rc` with `TW_EXCLUDE_DEFAULT_USB_INIT := true`: `ffs.adb` and `ffs.mtp` mounted with `no_disconnect=1`, `UDC "none"` + `rm f1` first on `none`, `0x0E8D:0x201D` `mtp,adb`, automatic `0x18D1:0xD001` ADB fallback, `start health-hal-2-1` on `fastboot`, and guarded `init.svc.adbd=stopped`
- `TW_BRIGHTNESS_PATH := "/sys/class/leds/lcd-backlight/brightness"`, `TW_NO_SCREEN_BLANK := true`, `BOARD_HAS_NO_SELECT_BUTTON := true`, `TW_MTP_DEVICE := "LAVA Z3 UP 2"`, plus `OF_HIDE_NOTCH=1` and `OF_FLASHLIGHT_ENABLE=0` on `fox_11.0`
- `preloader_a` / `preloader_b` block symlinks alongside `mtk_plpath_utils`
- `health-hal-2-1` started on `hwservicemanager.ready=true` and `sys.usb.config=fastboot` so `fastbootd` never hangs waiting for `android.hardware.health@2.0::IHealth/default`
- `teed` as `system:system` with `SYS_RAWIO`, `--sdrpmbdev /dev/mmcblk0rpmb`, and `/protect_f`
- `prep_tk_decrypt.sh` syncs `ro.build.version.release` and `security_patch` from `/system/build.prop` before starting Keymaster
- `KeyStorage.cpp` patch defaults missing `stretching` to `nopassword`; `Unmap_Super_Devices()` patch handles missing `product_a` on GSIs
- `install_keyring`, single-path `0660 system:system` TEE device permissions, `panic_on_oops 0`, and `errors=remount-ro`

## Building

See **[GUIDE.md § 8](GUIDE.md#8-building-from-source)** for GitHub Actions and local build instructions for both `main` (TWRP 11) and `fox_11.0` (OrangeFox 11).

## License & Disclaimer

- The device tree configuration files, scripts, workflows, and documentation are licensed under the **Apache License 2.0** (see [`LICENSE`](LICENSE)).
- Prebuilt binaries extracted from stock firmware (`prebuilt/kernel`, `prebuilt/dtb.img`, `recovery/root/first_stage_ramdisk/*`, `recovery/root/vendor/*`, and `mtk_plpath_utils`) remain the property of their respective owners (Lava, MediaTek, TrustKernel, and AOSP/GPLv2 kernel contributors) and are included solely for building recovery images. No personal device data, IMEIs, or user keys are included.
- Flash at your own risk; always keep backups of your stock `boot.img`, `vbmeta.img`, `nvram`, and `nvdata`.

