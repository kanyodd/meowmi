# One UI 9 for the Galaxy Note 20 Ultra Exynos (c2s): port status

WORK IN PROGRESS. Never built or booted. Do not flash.

Base: UN1CA `seventeen` (7fd566b0). Exynos 990 parts: ArtisanROM (b576e112), GPL-3.0. Main test phone: SM-N986B
(`dtbo.img`); SM-N985F uses `dtbo_lte.img`, picked by `target/c2s/installer/install-end.edify`.

## Done
- Platform/target config, installer, debloat, `dtbo_lte.img` in the target files
- Kernel module with pinned commits; the KernelSU patch was checked against the pinned commit
- Vendor, audio 6.0, UWB, storage and misc modules; Android 17 fixes from exynos9820 and sm8250
- SELinux 30.0 mapping with undeclared (Qualcomm) types filtered out at build time

## Left before a first build
- `prebuilts/samsung/p3sxxx` vendor subset (42 files, 6.4 MB) is NOT in the repo yet: copy it from ArtisanROM
- libui gralloc2 HEX_PATCHes from `platform/exynos9820/patches/miscs` (boot blocker: the vendor has mapper 2.1)
- Check the `blobs` and `miscs` modules of exynos9820 for 32-bit libraries arm32_runtime relies on
- Check that un17 uses `target/c2s/{vintf,dvfs,overlay}`; module descriptions still name the S10/SM8250
- CI: c2s choice, `platform/exynos990` sparse path, `p3sxxx` in `.github/prebuilt-paths`, uploads off
- Source check: donor paths, helper names, XML, simulated config, dtbo_lte end to end

## Known behaviour
- /data is NOT encrypted (`fileencryption=ice` is removed, as in ArtisanROM)
- Not ported: camera, eden, midas, S Pen air actions, WFD, adaptive refresh rate
