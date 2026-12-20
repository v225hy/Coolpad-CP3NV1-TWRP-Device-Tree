# OrangeFox 12.1 Device Tree for Coolpad CP3NV1

Device tree for Coolpad CP3NV1 (Unisoc UMS9620 / board 2262SG), generated from
the stock Android 13 `vendor_boot` image. Use this branch (`ofrp-12.1`) with
the OrangeFox `fox_12.1` source tree. For plain TWRP use `main`; for SHRP use
`shrp-12.1`.

## Build

GitHub Actions workflow (`Lazy_Action-Recoverys-Builder` -> `OrangeFox [OFRP]`):

- `MANIFEST_BRANCH`: `12.1`
- `DEVICE_TREE`: `https://github.com/v225hy/Coolpad-CP3NV1-TWRP-Device-Tree`
- `DEVICE_TREE_BRANCH`: `ofrp-12.1`
- `BUILD_TARGET`: `vendorboot`

Manual build with OrangeFox sync scripts:

```bash
git clone https://gitlab.com/OrangeFox/sync.git
cd sync
./orangefox_sync.sh --branch 12.1 --path ~/OrangeFox/fox_12.1

cd ~/OrangeFox/fox_12.1
git clone -b ofrp-12.1 https://github.com/v225hy/Coolpad-CP3NV1-TWRP-Device-Tree device/coolpad/cp3nv1

source build/envsetup.sh
lunch twrp_cp3nv1-eng
mka adbd vendorbootimage
```

The device tree also works from `device/Coolpad/cp3nv1`, which is where the
workflow places it because `PRODUCT_BRAND := Coolpad`.

Output: `out/target/product/cp3nv1/OrangeFox*.img` and `OrangeFox*.zip`. Flash
`vendor_boot`; keep the stock `boot.img` in place.

## Source overlay

The stock Unisoc sources need changes in `bootable/recovery`, `system/core`,
`system/vold` and `vendor/twrp` (decryption, DRM legacy modeset, early adb,
erofs read-only mounts, super size, fastbootd slot fallback, SC27XX haptics).
They are kept in `prebuilt/sourcecode/files` and listed in
`prebuilt/sourcecode/source-files.txt`.

On this branch the overlay files are merged with the OrangeFox `fox_12.1`
sources, so OrangeFox features (password backup, Fox_Home storage handling,
vendor/twrp `orangefox_soong.mk` include, `TW_NO_HAPTICS`, etc.) are preserved.

`BoardConfig.mk` runs `prebuilt/sourcecode/patch.sh` automatically during
`lunch`/build, so no manual patching step is needed. The script is idempotent
and saves the original files under `prebuilt/sourcecode/original/`
(git-ignored).

Manual helpers:

```bash
sh device/coolpad/cp3nv1/prebuilt/sourcecode/patch.sh --check   # show status
sh device/coolpad/cp3nv1/prebuilt/sourcecode/patch.sh           # apply
sh device/coolpad/cp3nv1/prebuilt/sourcecode/recovery.sh        # restore originals
```

## Device notes

- `prebuilt/dtb.img` is the stock DTB rebuilt from `prebuilt/dtb.dts` with
  `loglevel=1` and without `initcall_debug`.
- Recovery resources are merged into the single vendor ramdisk
  (`BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := false`,
  `BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true`); OrangeFox detects
  this through `BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT`.
- `recovery/root/init.custom.rc` brings up the configfs adb gadget (18D1:D001)
  early for recovery mode only (`ro.twrp.fastbootd=0`), keeps SELinux
  permissive, and writes `0` to `/sys/bus/spi/devices/spi1.0/ts_suspend` on
  boot so the chipone touch driver starts before the UI.
- `recovery/root/init.recovery.agn2262SG.rc` matches the stock
  `androidboot.hardware=agn2262SG` and imports `init.recovery.common.rc` and
  `init.custom.rc`.
- MTP is disabled with `TW_EXCLUDE_MTP := true` so the configfs adb-only
  gadget stays connected.
- `recovery/root/sepolicy` is the stock vendor policy patched permissive for
  `init` and `recovery`. To regenerate it, build `tools/patch_stock_sepolicy.c`
  against static `libsepol`, set `SEPOLICY_PATCHER` to the binary, and run
  `tools/patch_stock_sepolicy.sh`.
- `recovery/root/system/etc/recovery.fstab` and `twrp.fstab` no longer carry
  the duplicate `/system ext4` entry that broke logical partition mapping in
  fastbootd.
- OrangeFox UI settings live in `fox_cp3nv1.mk` (1080 x 2408 display, status
  bar, quick backup list, legacy time fixup, partition tools).
