# TWRP & OrangeFox Device Tree for Lava Z3 UP 2 (`Z3_UP_2` / `k62v1_64_bsp`)

> **Firmware Base**
> Built and verified from **`Lava_z3_up_stockRom.zip`** (`LAVA_Z3_UP_2b_SW_V01_HW_V2.0.0`, security patch `2022-05-05`).
> Always back up your stock `boot.img` and `vbmeta.img` before testing or flashing.

## Verified Hardware / Firmware Specs
| Field | Value |
|---|---|
| Device / Product | `Z3_UP_2` / `Z3_UP_2b` (`LAVA Z3 UP 2`) |
| Board / Platform | `k62v1_64_bsp` / `mt6765` (`ro.hardware=mt6762`, 8x Cortex-A53) |
| Build Fingerprint | `LAVA/Z3_UP_2b/Z3_UP_2:11/RP1A.200720.011/56:user/release-keys` |
| Android Version | 11 (SDK 30, first API level 30, VNDK 30, patch `2022-05-05`) |
| Kernel | Linux `4.19.127` (`Image.gz`, clang 11.0.1, `CONFIG_RD_GZIP=y` only) |
| Boot Header | v2, page size `2048`, cmdline `bootopt=64S3,32N2,64N2 buildvariant=user` |
| Offsets | base `0x40000000`, kernel `0x00080000`, ramdisk `0x11b00000`, tags/dtb `0x07880000` |
| Boot Partition | `33554432` bytes (32 MB), **A/B Virtual A/B**, **Recovery-as-Boot** (`no_recovery=true`) |
| Dynamic Partitions | `super` (`4294967296` bytes), group `main` (`4292870144` bytes): `system`, `vendor`, `product` |
| Metadata / Userdata | `/dev/block/platform/bootdevice/by-name/md_udc` (`/metadata`), `userdata` (FBEv2 + metadata encryption) |
| TEE / Crypto | TrustKernel (`keymaster@4.0-service.trustkernel`, `gatekeeper.trustkernel.so`) |
| Touchscreen / Display | `goodix,touch`, 720x1600 IPS LCD (`ro.sf.lcd_density=320`, 60 Hz) |
| AVB | `SHA256_RSA2048`, rollback locations: recovery=1, vbmeta_system=2, boot=3, vbmeta_vendor=4 |

## Latest Pre-Releases (V01)
- **TWRP 11 (`main`):** [`twrp11-V01-run-8`](https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2/releases/tag/twrp11-V01-run-8)
- **OrangeFox 11 (`fox_11.0`):** [`orangefox11-V01-run-7`](https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2/releases/tag/orangefox11-V01-run-7)

## How to Build (GitHub Actions)
1. Go to the **Actions** tab.
2. Run **Build TWRP for LAVA Z3 UP 2** (branch `main`) or **Build OrangeFox for LAVA Z3 UP 2** (branch `fox_11.0`).
3. Download `boot.img` from the **Releases** page or workflow artifacts.

## How to Build Locally
```bash
mkdir -p ~/twrp && cd ~/twrp
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-11
repo sync -c --force-sync --no-clone-bundle --no-tags -j$(nproc)
# Copy this folder to ~/twrp/device/lava/Z3_UP_2
export ALLOW_MISSING_DEPENDENCIES=true
source build/envsetup.sh
lunch twrp_Z3_UP_2-eng
mka bootimage -j$(nproc)
# Output: out/target/product/Z3_UP_2/boot.img
```

## Flashing & Testing
> Requires an unlocked bootloader. Keep a copy of your exact **stock `boot.img`** and **`vbmeta.img`** before flashing.

1. Reboot into fastboot (`adb reboot bootloader`).
2. Disable AVB verification (if not already disabled):
   ```bash
   fastboot --disable-verity --disable-verification flash vbmeta vbmeta.img
   ```
3. **Temporary test boot:**
   ```bash
   fastboot boot boot.img
   ```
4. **Flash on active slot (dual-boot Recovery-as-Boot):**
   ```bash
   fastboot flash boot_a boot.img
   fastboot reboot
   ```
   Normal power-on and **Reboot → System** boot Android 11; **Power + Vol Up** and `adb reboot recovery` boot recovery. To restore stock Android:
   ```bash
   fastboot flash boot_a stock_boot.img
   fastboot reboot
   ```

## Dual-Boot, USB, Display & TrustKernel Decryption
- Dual-boot `first_stage_ramdisk/avb/{q,r,s}-gsi.avbpubkey` and static `first_stage_ramdisk/system/bin/e2fsck`
- CI boot image patching strips `twrpfastboot=1` and duplicate `buildvariant=eng`, keeping stock cmdline `bootopt=64S3,32N2,64N2 buildvariant=user`, recomputing header SHA-1 ID, and aligning the salted `AVB0` footer to 4096 bytes
- `recovery/root/init.recovery.usb.rc` with `TW_EXCLUDE_DEFAULT_USB_INIT := true`: configfs `ffs.adb` and `ffs.mtp` mounted with `no_disconnect=1`, `UDC "none"` unbind before rebinding, `0x0E8D:0x201D` `mtp,adb`, and automatic `0x18D1:0xD001` ADB fallback
- `TW_BRIGHTNESS_PATH := "/sys/class/leds/lcd-backlight/brightness"`, `TW_NO_SCREEN_BLANK := true`, `BOARD_HAS_NO_SELECT_BUTTON := true`, `TW_MTP_DEVICE := "LAVA Z3 UP 2"`, plus `OF_HIDE_NOTCH=1` and `OF_FLASHLIGHT_ENABLE=0` on `fox_11.0`
- `preloader_a` / `preloader_b` block symlinks alongside `mtk_plpath_utils` in `init.recovery.mt6762.rc` and `init.recovery.mt6765.rc`
- `recovery/root/vendor/bin/teed` as `system:system` with `SYS_RAWIO`, `--sdrpmbdev /dev/mmcblk0rpmb`, and `/protect_f`
- `android.hardware.keymaster@4.0-service.trustkernel`, `gatekeeper@1.0-service`, and `boot@1.1-service`
- `recovery/root/system/etc/ld.config.txt`, `system/etc/vintf/manifest.xml`, and `vendor/etc/vintf/manifest.xml`
- `recovery/root/system/bin/prep_tk_decrypt.sh` syncs `ro.build.version.release` and `security_patch` from `/system/build.prop` before starting Keymaster
- `KeyStorage.cpp` patch defaults missing `stretching` to `nopassword`; `Unmap_Super_Devices()` patch handles missing `product_a` on GSIs
- `install_keyring`, single-path `0660 system:system` TEE device permissions, `panic_on_oops 0`, and `errors=remount-ro`
