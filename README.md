# TWRP Device Tree for Lava Z3 UP 2 (`Z3_UP_2` / `k62v1_64_bsp`)

> **Firmware Version Warning (Read First!)**
> This tree was extracted and verified from **`Lava_Z3_UP_2_SW_V09_HW_V2.0_20240222`** (because the V01 zip on Google Drive hit Google's `downloadQuotaExceeded` / `userRateLimitExceeded` limits).
> If your phone is currently running **V01**, **do NOT flash this `boot.img` permanently** without first matching firmware or replacing `prebuilt/kernel` and `prebuilt/dtb.img` with V01's stock copies. Always test first with `fastboot boot boot.img`.

## Verified Hardware / Firmware Specs
| Field | Value |
|---|---|
| Device / Product | `Z3_UP_2` (`LAVA Z3 UP 2`) |
| Board / Platform | `k62v1_64_bsp` / `mt6765` (8x Cortex-A53) |
| Build Fingerprint | `LAVA/Z3_UP_2/Z3_UP_2:11/RP1A.200720.011/158:user/release-keys` |
| Android Version | 11 (SDK 30, first API level 30, VNDK 30) |
| Kernel | Linux `4.19.127` (`Image.gz`, clang 11.0.1) |
| Boot Header | v2, page size `2048`, cmdline `bootopt=64S3,32N2,64N2 buildvariant=user` |
| Offsets | base `0x40000000`, kernel `0x00080000`, ramdisk `0x11b00000`, tags/dtb `0x07880000` |
| Boot Partition | `33554432` bytes (32 MB), **A/B Virtual A/B**, **Recovery-as-Boot** (`no_recovery=true`) |
| Dynamic Partitions | `super` (`4294967296` bytes), group `main` (`4292870144` bytes): `system`, `vendor`, `product` |
| Metadata / Userdata | `/dev/block/platform/bootdevice/by-name/md_udc` (`/metadata`), `userdata` (FBEv2 + metadata encryption) |
| TEE / Crypto | TrustKernel (`keymaster@4.0-service.trustkernel`, `gatekeeper.trustkernel.so`) |
| Touchscreen / Display | `goodix,touch`, 720x1600 IPS LCD (`ro.sf.lcd_density=320`, 60 Hz) |
| AVB | `SHA256_RSA2048`, rollback locations: recovery=1, vbmeta_system=2, boot=3, vbmeta_vendor=4 |

## How to Build (GitHub Actions — Recommended)
1. Push this directory to a GitHub repository (e.g. `android_device_lava_Z3_UP_2`).
2. Go to the **Actions** tab → **Build TWRP for LAVA Z3 UP 2** → **Run workflow**.
3. Wait for the build to finish and download `boot.img` from the **Releases** page (or the `TWRP-Z3_UP_2-boot-img` workflow artifact).

- **Latest pre-release:** [`v1.0.0-twrp11-V09`](https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2/releases/tag/v1.0.0-twrp11-V09) (built from commit `06894f8`, run `#51315701240`)

## How to Build Locally (Linux, 16 GB+ RAM, 100 GB+ free disk)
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

## Flashing & Testing (Unlocked Bootloader Required)
> Keep a copy of your exact **stock `boot.img`** and **`vbmeta.img`** before flashing anything.

1. Reboot into fastboot (`adb reboot bootloader`).
2. Disable AVB verification (if not already disabled):
   ```bash
   fastboot --disable-verity --disable-verification flash vbmeta vbmeta.img
   ```
3. **Temporary test boot (recommended first!):**
   ```bash
   fastboot boot boot.img
   ```
4. **Permanent install (Recovery-as-Boot):**
   Once booted into TWRP, go to **Advanced → Flash Current TWRP** (do NOT blindly flash `boot.img` over your stock boot partition if it replaces your OS kernel/ramdisk on a different firmware version!).
   To restore stock, reflash your matching stock `boot.img` via `fastboot flash boot boot.img` (or SP Flash Tool / `mtkclient`).

## Switching This Tree to V01 Firmware
If you obtain your V01 `boot.img`, replace:
- `prebuilt/kernel` (from unpacked V01 `boot.img`)
- `prebuilt/dtb.img` (from unpacked V01 `boot.img`)
- Update offsets/cmdline/fingerprint in `BoardConfig.mk` and `twrp_Z3_UP_2.mk` only if V01 differs.

## TrustKernel FBEv2 Decryption & Boot Control
This tree includes the extracted stock **V09** vendor decryption and boot control stack (~3.4 MB total):
- `recovery/root/vendor/bin/teed`
- `recovery/root/vendor/bin/hw/android.hardware.keymaster@4.0-service.trustkernel`
- `recovery/root/vendor/bin/hw/android.hardware.gatekeeper@1.0-service`
- `recovery/root/vendor/bin/hw/android.hardware.boot@1.1-service`
- All recursively traced vendor `.so` dependencies (`libteec.so`, `libkeymaster4*.so`, `libkmsetkey.so`, `gatekeeper.trustkernel.so`, `kmsetkey.trustkernel.so`, `android.hardware.boot@1.0-impl-1.1-mtkimpl.so`, `libhidltransport.so`, `vendor.mediatek.hardware.keymaster_attestation@1.0/1.1.so`, `libsoft_attestation_cert.so`)
- `recovery/root/vendor/app/t6/` (TAs, `cfg.ini`, and `keybox_crypt`)
- Minimal `recovery/root/vendor/etc/vintf/manifest.xml` + `manifest/android.hardware.boot@1.1.xml`
- Services wired in `init.recovery.mt6765.rc` / `init.recovery.mt6762.rc` and `BoardConfig.mk` (`TW_INCLUDE_CRYPTO`, `TW_INCLUDE_CRYPTO_FBE`, `TW_INCLUDE_FBE_METADATA_DECRYPT`, `TW_USE_FSCRYPT_POLICY := 2`, matching `2024-03-05` security patch level).

> Note: TrustKernel TAs and Keymaster blobs come from **V09** (`LAVA_Z3_UP_2_SW_V09_HW_V2.0_20240222`). If your phone is still running **V01**, decryption may not unlock V01 keys until firmware matches or V01 blobs are substituted.
