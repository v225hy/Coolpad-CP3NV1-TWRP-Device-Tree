# TWRP Device Tree for coolpad cp3nv1

This tree was generated from a stock Android 13
Unisoc `vendor_boot` image. Build it with the `twrp-12.1`
source branch and lunch target `twrp_cp3nv1-eng`.

The stock DTB, first-stage fstab, kernel modules, recovery init/ueventd files,
SELinux context files, and vendor runtime are retained under `recovery/root`
and copied to `vendor_ramdisk`.
The generated image is `vendor_boot.img`; keep the stock `boot.img` in place.
Recovery resources are merged into the single vendor ramdisk (no recovery fragment).
The DTB bootargs are set to `loglevel=1`; `prebuilt/dtb.dts` is the decompiled DTS source and `prebuilt/dtb.img` is rebuilt from it.
`init.custom.rc` brings up the configfs adb gadget (18D1:D001) in `on late-init` and starts adbd before recovery is launched, for early log capture. The stock vendor SELinux policy in `recovery/root/sepolicy` is patched permissive for init/recovery with `tools/patch_stock_sepolicy.sh`.
TWRP MTP is disabled with `TW_EXCLUDE_MTP := true` so the UI keeps the configfs adb-only gadget instead of switching `sys.usb.config` to `mtp,adb` (which is not wired in the configfs triggers).

`prebuilt/sourcecode` contains the source overlay required for decryption.
Run `./patch.sh` from that directory before building; it backs up each replaced
source file to `original`. Run `./recovery.sh` to restore those originals.

This image carries a stock vendor SELinux policy. The SPRD builder compiles
`tools/patch_stock_sepolicy.c` and runs `tools/patch_stock_sepolicy.sh`
automatically. For a local build, compile the C helper against static
`libsepol`, set `SEPOLICY_PATCHER` to it, then run the shell helper; it rebuilds
`recovery/root/sepolicy` from `prebuilt/sepolicy.stock` with `init` and
`recovery` permissive.
This device uses the SC27XX input vibrator overlay.
This platform also includes the UMS9620/UMS9230 legacy DRM modeset overlay.
init.custom.rc writes 0 to /sys/bus/spi/devices/spi1.0/ts_suspend on boot so the chipone touch driver starts before the UI instead of waiting for its 15s delayed firmware work. TWRP also mounts erofs partitions read-only.
