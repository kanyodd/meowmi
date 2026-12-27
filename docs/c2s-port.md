# One UI 9 for the Galaxy Note 20 Ultra Exynos (c2s): port status

EXPERIMENTAL. The source is merged and checked, but it was never built or booted.

Base: UN1CA `seventeen` (7fd566b0). Exynos 990 parts: ArtisanROM (b576e112), GPL-3.0. Main test phone: SM-N986B
(`dtbo.img`); SM-N985F uses `dtbo_lte.img`, picked by `target/c2s/installer/install-end.edify`.

## Done
- Platform/target config, installer, debloat, `dtbo_lte.img` in the target files
- Kernel module with pinned commits; the KernelSU patch was checked against the pinned commit
- Vendor, audio 6.0, UWB, storage and misc modules; Android 17 fixes from exynos9820 and sm8250
- SELinux 30.0 mapping with undeclared (Qualcomm) types filtered out at build time

- Donor files `prebuilts/samsung/p3sxxx` (vendor subset, G998BXXSGHYH1), pinned: no automatic update entry
- libui gralloc2 and libstagefright patches from exynos9820, which uses the same source firmware
- CI: choose `exynos990: c2s`; GoFile and Hugging Face uploads are off by default

## Checked on the source only
- Shell and XML syntax, module function names, donor paths, simulated config (same variables as c2q)
- 32-bit vendor libraries against the arm32 runtime: what is left is in the VNDK 30 APEX, except libOpenCL
  (camera libraries) and liboemcrypto (removed as in ArtisanROM, so Widevine is probably L3)
- The SELinux filter on the real 30.0 mapping and the c2s vendor policy, with a stand-in for the platform policy

## Only a build can tell
- Smali and hex patches against the decoded source firmware, blobs taken from the stock N986B firmware
- The kernel build, SELinux compilation with the real platform policy, final partition sizes

## Known behaviour
- /data is NOT encrypted (`fileencryption=ice` is removed, as in ArtisanROM)
- Not ported: camera, eden, midas, S Pen air actions, WFD, adaptive refresh rate
- If the screen shows glitches or SurfaceFlinger crashes, try the skiaglthreaded props of exynos9820 miscs
