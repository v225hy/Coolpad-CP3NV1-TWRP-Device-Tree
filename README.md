# TWRP Device Tree for Coolpad CP3NV1

Device tree for Coolpad CP3NV1 (Unisoc UMS9620 / board 2262SG), generated from
the stock Android 13 `vendor_boot` image. Use the `twrp-12.1` source branch.

## Build

```bash
repo init --depth=1 -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-12.1
repo sync -c -j$(nproc)
git clone https://github.com/v225hy/Coolpad-CP3NV1-TWRP-Device-Tree device/coolpad/cp3nv1

source build/envsetup.sh
lunch twrp_cp3nv1-eng
mka vendorbootimage
```

Output: `out/target/product/cp3nv1/vendor_boot.img` (100 MB, single vendor
ramdisk). Flash only `vendor_boot`; keep the stock `boot.img` in place.

`recoveryimage` and `bootimage` are mapped to `vendorbootimage` in
`BoardConfig.mk`, so workflows that build either of those goals produce
`vendor_boot.img` as well.

The device tree works in both `device/coolpad/cp3nv1` and
`device/Coolpad/cp3nv1` (used by workflows that derive the directory from
`PRODUCT_BRAND`). Select `vendorboot` in Actions to publish `vendor_boot.img`.

A full `repo sync` of the minimal manifest is expected (`prebuilts/misc`
provides `commons-cli-1.2` and the robolectric runtimes used by the build).

## Source overlay

The stock Unisoc sources need small changes in `bootable/recovery`,
`system/core` and `vendor/twrp` (decryption, DRM legacy modeset, early adb,
erofs read-only mounts, super size, fastbootd slot fallback, SC27XX haptics).
They are kept in `prebuilt/sourcecode/files` and listed in
`prebuilt/sourcecode/source-files.txt`.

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
  `BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true`).
- `recovery/root/init.custom.rc` brings up the configfs adb gadget (18D1:D001)
  early for recovery mode only (`ro.twrp.fastbootd=0`), keeps SELinux
  permissive, and writes `0` to `/sys/bus/spi/devices/spi1.0/ts_suspend` on
  boot so the chipone touch driver starts before the UI.
- `recovery/root/init.recovery.agn2262SG.rc` matches the stock
  `androidboot.hardware=agn2262SG` and imports `init.recovery.common.rc` and
  `init.custom.rc`.
- TWRP MTP is disabled with `TW_EXCLUDE_MTP := true` so the configfs adb-only
  gadget stays connected.
- `recovery/root/sepolicy` is the stock vendor policy patched permissive for
  `init` and `recovery`. To regenerate it, build `tools/patch_stock_sepolicy.c`
  against static `libsepol`, set `SEPOLICY_PATCHER` to the binary, and run
  `tools/patch_stock_sepolicy.sh`.
- `recovery/root/system/etc/recovery.fstab` and `twrp.fstab` no longer carry
  the duplicate `/system ext4` entry that broke logical partition mapping in
  fastbootd.
