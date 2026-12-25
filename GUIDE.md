# Complete Guide — LAVA Z3 UP 2 Custom Recovery (TWRP 11 & OrangeFox 11)

This guide covers everything from flashing and dual-booting to GSI/Magisk usage, troubleshooting, and building from source for the **LAVA Z3 UP 2** (`Z3_UP_2` / `Z3_UP_2b` / `k62v1_64_bsp` / `mt6765`).

> **Authoritative Firmware Base:** `Lava_z3_up_stockRom.zip` (`LAVA_Z3_UP_2b_SW_V01_HW_V2.0.0`, Android 11, security patch `2022-05-05`).
> **Hardware Status:** Core dual-boot, TrustKernel FBEv2 decryption, MTP+ADB, and display/wake were hardware-verified on `orangefox11-V01-run-7` / `twrp11-V01-run-8`; `orangefox11-V01-run-8` / `twrp11-V01-run-9` add the live-proven `health-hal-2-1` `fastbootd` fix.

---

## 1. Stable Releases & Checksums

| Recovery | Tag | Direct Download | Payload / Free (32 MiB) | SHA-256 | MD5 |
|---|---|---|---|---|---|
| **OrangeFox 11** (`fox_11.0`) | [`orangefox11-V01-run-8`](https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2/releases/tag/orangefox11-V01-run-8) | [`boot.img`](https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2/releases/download/orangefox11-V01-run-8/boot.img) | `28.05 MiB` / `3.95 MiB` free | `436f4050e2e6a0e501c4266433267e260fb0bc357f60872b3fad5f83dde3566a` | `db6884ee47c220809b0a0e1b481cbd17` |
| **TWRP 11** (`main`) | [`twrp11-V01-run-9`](https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2/releases/tag/twrp11-V01-run-9) | [`boot.img`](https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2/releases/download/twrp11-V01-run-9/boot.img) | `31.17 MiB` / `0.83 MiB` free | `81be395603397b282ce1d4c3f507944a1be484d5fced3c52f1042ba6c019074d` | `b442aeac979f1024fb1b9597a0f3b68c` |

Verify downloaded files in Windows PowerShell before flashing:

```powershell
Get-FileHash -Algorithm SHA256 .\boot.img
```

---

## 2. Prerequisites & Safety Backups

1. **Unlocked bootloader** (required to flash custom `boot_a` / disable AVB).
2. **Stock firmware backups** from your exact `Lava_z3_up_stockRom.zip` (V01):
   - Keep `stock_boot.img` and `vbmeta.img` on your PC so you can restore anytime.
3. **Platform tools** (`adb` & `fastboot`) and MediaTek/Google USB drivers on Windows.
4. **Verify active slot** before flashing (typically slot `_a`):
   ```powershell
   adb reboot bootloader
   fastboot getvar current-slot
   ```
5. **Recommended first backup inside recovery:** After booting recovery, immediately back up `NVRAM`, `NVData`, `Persist`, `Protect F`, `Proinfo`, and `Boot` to a MicroSD card or copy them to your PC over MTP. (These hold IMEI and Wi-Fi/BT calibration.)

---

## 3. Flashing Instructions

### Option A: Fastboot (Recommended)

```powershell
adb reboot bootloader

# Only needed once if AVB verification is not already disabled:
fastboot --disable-verity --disable-verification flash vbmeta vbmeta.img

# Flash either OrangeFox or TWRP boot.img to your active slot (usually boot_a):
fastboot flash boot_a boot.img

# Normal reboot into Android 11:
fastboot reboot
```

*(If `current-slot` returned `b`, flash `boot_b` instead of `boot_a`.)*

### Option B: Restore Stock Android Boot

```powershell
adb reboot bootloader
fastboot flash boot_a stock_boot.img
fastboot reboot
```

### Option C: Switching Between OrangeFox and TWRP

Both are standalone dual-boot `boot.img` files for `boot_a`. Flash the other image over `boot_a` via `fastboot` (or from inside recovery: **Install Image → Boot**).

---

## 4. Dual-Boot Usage (Recovery-as-Boot)

The LAVA Z3 UP 2 has **no dedicated `recovery` partition** (`no_recovery=true`). Both Android's normal boot and custom recovery live inside `boot_a`:

| Action | Boots Into |
|---|---|
| Normal power-on | Android 11 |
| `fastboot reboot` | Android 11 |
| Recovery → **Reboot → System** | Android 11 |
| Power off → hold **Power + Vol Up** | Custom Recovery (OrangeFox / TWRP) |
| `adb reboot recovery` | Custom Recovery (OrangeFox / TWRP) |
| `adb reboot bootloader` | Fastboot / Bootloader |
| Recovery → **Reboot → Fastboot** | Fastbootd (userspace dynamic partitions) |

---

## 5. Post-Flash Verification Checklist

Boot into recovery (`adb reboot recovery` or **Power + Vol Up**) and confirm:

1. **Internal Storage:** Files under `/sdcard` (`Android`, `DCIM`, `Documents`, `Download`, etc.) are readable and decrypted.
2. **Simultaneous MTP + ADB:**
   - Windows File Explorer shows **`LAVA Z3 UP 2`** and lets you browse Internal Storage.
   - PowerShell command confirms both `ffs.mtp` and `ffs.adb` are active together:
     ```powershell
     adb shell 'getprop sys.usb.config; getprop sys.usb.state; getprop sys.usb.ffs.ready; getprop sys.usb.ffs.mtp.ready; ls -la /config/usb_gadget/g1/configs/b.1; ls -la /sdcard | head -n 15'
     ```
     Expected output:
     - `mtp,adb`
     - `mtp,adb`
     - `1`
     - `1`
     - `f1 -> ../../../../usb_gadget/g1/functions/ffs.mtp`
     - `f2 -> ../../../../usb_gadget/g1/functions/ffs.adb`
3. **Display / Input:** Touch works, waterdrop notch/clock is clear, brightness slider adjusts backlight, and locking/waking the screen works cleanly.
4. **Dual-Boot:** Tap **Reboot → System** → Android 11 boots normally. Run `adb reboot recovery` → recovery opens again.

---

## 6. Flashing GSIs, Custom ROMs & Magisk

### Dynamic Partitions & GSIs
- `super` size is `4294967296` bytes (`4 GiB`), group `main` (`4292870144` bytes).
- Both recoveries include `fastbootd`, `lptools`, stock `first_stage_ramdisk/avb/{q,r,s}-gsi.avbpubkey`, and the `Unmap_Super_Devices()` patch for GSIs that omit `product_a`.
- `prep_tk_decrypt.sh` dynamically reads `ro.build.version.release` and `ro.build.version.security_patch` from `/system/build.prop` before starting TrustKernel Keymaster, allowing decryption across different Android patch levels.
- When switching between stock ROM and a GSI, perform a **Format Data** (typing `yes`) inside recovery if encryption keys do not match.

### Verified Walkthrough — AndyYan LineageOS 18.1 GSI (`arm64_bvS`, Android 11)
Hardware-verified working: **Wi-Fi, SIM, camera, fingerprint, Bluetooth, GPS, speaker, microphone, and charging**.

1. Extract `lineage-18.1-20240121-UNOFFICIAL-arm64_bvS.img.xz` to get the `.img` file (vanilla, no GApps).
2. Boot into **clean `fastbootd`** *(avoid toggling `fastbootd` from normal TWRP via `setprop`, or `system_a` stays mapped and flashing fails with `No such file or directory`)*:
   ```powershell
   adb reboot bootloader
   fastboot reboot fastboot
   fastboot getvar is-userspace   # should return: yes
   ```
3. Delete `product_a`, resize `system_a`, and flash the GSI:
   ```powershell
   fastboot delete-logical-partition product_a
   fastboot resize-logical-partition system_a 1900000000
   fastboot flash system_a .\lineage-18.1-20240121-UNOFFICIAL-arm64_bvS.img
   ```
4. Return to bootloader Fastboot and disable AVB on **both** `vbmeta_a` and `vbmeta_system_a` (using the stock images from `Firmware\`):
   ```powershell
   fastboot reboot bootloader
   fastboot --disable-verity --disable-verification flash vbmeta_a "E:\path\to\Firmware\vbmeta.img"
   fastboot --disable-verity --disable-verification flash vbmeta_system_a "E:\path\to\Firmware\vbmeta_system.img"
   ```
5. Erase `userdata` *(prevents the initial Permission Controller crash and avoids the Windows `fastboot -w` error)* and reboot:
   ```powershell
   fastboot erase userdata
   fastboot reboot
   ```
   First boot takes ~2–5 minutes.

### Magisk & Root
- Both builds contain `/sbin` and `magiskboot`, so the known MediaTek `k62v1_64_bsp` **Magisk `#9900`** bootloop (triggered when `/sbin` is absent while `/debug_ramdisk` exists) does **not** affect these images.
- Because the device uses **Recovery-as-Boot**, patching `stock_boot.img` with Magisk replaces your custom recovery with stock recovery. To keep custom recovery **and** root, patch the dual-boot recovery `boot.img` itself in the Magisk app (with keep-verity/keep-forceencrypt matching your setup) and flash the patched output to `boot_a`.

---

## 7. Troubleshooting

### Phone boots straight into recovery after `Reboot → System`
- Confirm you flashed **`orangefox11-V01-run-8`** or **`twrp11-V01-run-9`** (older pre-dual-boot builds had `twrpfastboot=1` in the header cmdline, which blocked `ForceNormalBoot()`).
- If stuck, check `para` (`misc`) wasn't holding a `boot-recovery` BCB command, or flash `stock_boot.img` to verify Android boots cleanly.

### Internal Storage shows random encrypted folder names or is empty
- TrustKernel requires matching OS/patch properties and `install_keyring`. Check `/tmp/prep_tk.log`, `/tmp/t6/tkcore.log`, and `cat /proc/keys`:
  ```powershell
  adb shell 'cat /tmp/prep_tk.log; cat /proc/keys | head -n 20; getprop | grep trustkernel'
  ```
- If you previously flashed a different ROM/GSI without formatting data, run **Wipe → Format Data** (type `yes`) and reboot recovery.

### MTP or ADB not detected on Windows
- Check `adb shell 'getprop sys.usb.config; getprop sys.usb.state; getprop sys.usb.ffs.mtp.ready'`.
- If Windows shows an unknown device for `0x0E8D:0x201D`, install the standard Windows MTP / Google ADB USB driver via Device Manager → Update driver → *Browse my computer* → *Let me pick* → **ADB Interface** / **MTP USB Device**.
- Check USB cable (data cable, not charge-only) and rear motherboard USB ports.

### `fastbootd` hangs or `Writing 'system_a' FAILED (remote: 'No such file or directory')`
- **Hangs on `< waiting for any device >`:** Fixed in **`orangefox11-V01-run-8`** / **`twrp11-V01-run-9`** (starts `health-hal-2-1` automatically so `fastbootd` doesn't block on `IHealth/default`).
- **`Writing 'system_a' FAILED (remote: 'No such file or directory')`:** AOSP's `OpenPartition()` returns `-ENOENT` even when `system_a` is busy/mapped (`EBUSY`). Reboot cleanly via `fastboot reboot bootloader` → `fastboot reboot fastboot` and retry.

### Format Data fails with `Unable to unmap dynamic partitions`
- Fixed via the `Unmap_Super_Devices()` patch. If an older build caused it, update to `orangefox11-V01-run-8` or `twrp11-V01-run-9`.

### Soft-brick / Bootloop
1. Power off (or hold **Power + Vol Up** / **Power + Vol Down** to enter fastboot or recovery).
2. Flash stock `boot.img`:
   ```powershell
   fastboot flash boot_a stock_boot.img
   fastboot reboot
   ```
3. If fastboot is unreachable, use **SP Flash Tool** with `Lava_z3_up_stockRom.zip` (`MT6765_Android_scatter.txt`) to flash `boot_a` only (leave `userdata` unchecked to keep data).

---

## 8. Building From Source

### Option A: GitHub Actions (Recommended)
1. Fork this repository (`mohduzairnaim/android_device_lava_Z3_UP_2`).
2. Go to **Actions**:
   - Run **Build TWRP for LAVA Z3 UP 2** (branch `main`).
   - Run **Build OrangeFox for LAVA Z3 UP 2** (branch `fox_11.0`).
3. Both workflows automatically:
   - Sync the manifest, apply the `KeyStorage.cpp` and `Unmap_Super_Devices()` patches, and build `bootimage`.
   - Run the dual-boot post-build patcher (`twrpfastboot=1` removal, v2 header SHA-1 `id` recalculation, 4096-aligned salted `AVB0` footer).
   - Verify exact `33554432` byte size and upload artifacts + release assets.

### Option B: Local Build — TWRP 11 (`main`)
```bash
mkdir -p ~/twrp && cd ~/twrp
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-11
repo sync -c --force-sync --no-clone-bundle --no-tags -j$(nproc)
git clone -b main https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2.git device/lava/Z3_UP_2
export ALLOW_MISSING_DEPENDENCIES=true
source build/envsetup.sh
lunch twrp_Z3_UP_2-eng
mka bootimage -j$(nproc)
# Output: out/target/product/Z3_UP_2/boot.img
```

### Option C: Local Build — OrangeFox 11 (`fox_11.0`)
```bash
mkdir -p ~/fox && cd ~/fox
# Sync OrangeFox R11.x (fox_11.0) manifest, then:
git clone -b fox_11.0 https://github.com/mohduzairnaim/android_device_lava_Z3_UP_2.git device/lava/Z3_UP_2
source device/lava/Z3_UP_2/orangefox_env.sh
export ALLOW_MISSING_DEPENDENCIES=true
source build/envsetup.sh
lunch twrp_Z3_UP_2-eng
mka adbd bootimage -j$(nproc)
# Output: out/target/product/Z3_UP_2/boot.img
```

> **Important:** After a local build, run the dual-boot Python patcher from `.github/workflows/build_twrp.yml` (or `build_orangefox.yml`) on `boot.img` to strip `twrpfastboot=1`, refresh header SHA-1 `id`, and align the salted `AVB0` footer to 4096 bytes.

---

## 9. Technical Notes (Maintainers & Porters)

Key hardware-proven discoveries specific to **LAVA Z3 UP 2 (`k62v1_64_bsp` / MT6765)**:

1. **Dual-Boot Cmdline (`first_stage_init.cpp`):** Stock `lk.img` sets `androidboot.force_normal_boot=1`. AOSP 11's `ForceNormalBoot()` returns false whenever `twrpfastboot=1` is present in the boot header cmdline. Removing `twrpfastboot=1` and duplicate `buildvariant=eng` restores normal boot while keeping recovery accessible via `boot-recovery` BCB / **Power + Vol Up**.
2. **Stock `first_stage_ramdisk/`:** Requires `avb/{q,r,s}-gsi.avbpubkey` and static `system/bin/e2fsck` (`0755`, zero `PT_DYNAMIC` dependencies) alongside `fstab.mt6762` / `fstab.mt6765`.
3. **USB ConfigFS (`init.recovery.usb.rc`):** Stock Linux `4.19.127` uses `configfs` (no `/sys/class/android_usb/android0`). Using `TW_EXCLUDE_DEFAULT_USB_INIT := true`, mounting both `ffs.adb` and `ffs.mtp` with `no_disconnect=1` in `on init`, unbinding `UDC "none"` + removing `f1` before clearing `f2`/`f3`/`idVendor` on `sys.usb.config=none`, and using `0x0E8D:0x201D` (`mtp,adb`) keeps ADB alive while MTP runs, with automatic `0x18D1:0xD001` fallback if `sys.usb.ffs.mtp.ready=0`.
4. **TrustKernel FBEv2 Decryption:** `teed` runs as `system:system` with `capabilities SYS_RAWIO`, `--sdrpmbdev /dev/mmcblk0rpmb`, and `/protect_f`. Paired with `system/etc/vintf/manifest.xml`, `ld.config.txt`, `install_keyring` in `on init`, `prep_tk_decrypt.sh`, and the `KeyStorage.cpp` missing-`stretching` fallback (`nopassword`) compiled into `libtwrpfscrypt.so`.
5. **Display / Hardware:**
   - Backlight: `/sys/class/leds/lcd-backlight/brightness` (omitting `TW_MAX_BRIGHTNESS` lets `data.cpp` detect `max_brightness` dynamically).
   - `TW_NO_SCREEN_BLANK := true` avoids MTK wake-freeze while still dimming/blanking the backlight.
   - `OF_HIDE_NOTCH=1` and `OF_FLASHLIGHT_ENABLE=0` on `fox_11.0` (stock uses proprietary `mt6370` / `aw3641e` torch drivers).
   - `preloader_a` / `preloader_b` block symlinks match stock `init.mt6765.rc` for `mtk_plpath_utils` / OTA compatibility.
   - `ro.vendor.mtk_f2fs_enable=0` — stock uses `ext4` on `userdata` and `metadata` (`md_udc`).
   - `vendor/bin/install-recovery.sh` is empty, so stock Android will not overwrite `boot_a`.
6. **`fastbootd` (`health-hal-2-1`):** `fastbootd` queries `android.hardware.health@2.0::IHealth/default` before opening `/dev/usb-ffs/fastboot/ep0` or setting `sys.usb.ffs.ready=1`. Because `health-hal-2-1` is `disabled` in its `.rc` file, starting it on `hwservicemanager.ready=true` and `sys.usb.config=fastboot` (plus guarding `init.svc.adbd=stopped` with `&& property:sys.usb.config=adb`) fixes `fastboot reboot fastboot` hanging permanently.
