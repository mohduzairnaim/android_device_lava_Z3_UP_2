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
- **TWRP 11 (`main`):** [`twrp11-V01-run-3`](https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2/releases/tag/twrp11-V01-run-3)
- **OrangeFox 11 (`fox_11.0`):** [`orangefox11-V01-run-3`](https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2/releases/tag/orangefox11-V01-run-3)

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
4. **Flash on active slot (Recovery-as-Boot):**
   If your MediaTek bootloader rejects `fastboot boot`, flashing `boot.img` replaces Android's boot ramdisk until you restore stock:
   ```bash
   fastboot flash boot_a boot.img
   fastboot reboot
   ```
   To restore stock Android:
   ```bash
   fastboot flash boot_a stock_boot.img
   fastboot reboot
   ```

## TrustKernel FBEv2 Decryption & Boot Control
This tree includes the extracted vendor decryption and boot control stack (verified byte-for-byte identical between V01 and V09):
- `recovery/root/vendor/bin/teed` (configured with `--sdrpmbdev /dev/mmcblk0rpmb` and `/protect_f -> /mnt/vendor/protect_f`)
- `recovery/root/vendor/bin/hw/android.hardware.keymaster@4.0-service.trustkernel`
- `recovery/root/vendor/bin/hw/android.hardware.gatekeeper@1.0-service`
- `recovery/root/vendor/bin/hw/android.hardware.boot@1.1-service`
- `recovery/root/system/etc/ld.config.txt` (includes `/vendor/${LIB}` and `/vendor/${LIB}/hw`)
- All recursively traced vendor `.so` dependencies and `recovery/root/vendor/app/t6/` TAs
- Minimal `recovery/root/vendor/etc/vintf/manifest.xml` + `manifest/android.hardware.boot@1.1.xml`
- Services wired in both `init.recovery.mt6762.rc` and `init.recovery.mt6765.rc` (`u:r:recovery:s0`, `oneshot`, explicit `LD_LIBRARY_PATH`).
