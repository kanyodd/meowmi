# One UI 9 for the Galaxy Note 20 Ultra Exynos (c2s): port status

EXPERIMENTAL. It builds in CI, but it was never flashed or booted.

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

## Built in CI (f7f1d169, 2026-12-27)
- All modules, mods and APKs/JARs, the kernel and the signed flashable zip
- Partitions (EROFS) take 9,424,007,168 of the 10,271,850,496 bytes in `group_basic`
- That build skipped the UWB callback guard, because the One UI 9 init script has no `uwb_key` line. Use a later one

## Not tested on a device
- Boot, SELinux at run time, camera, S Pen, Bluetooth, modem, fingerprint, UWB

## Known behaviour
- /data is NOT encrypted (`fileencryption=ice` is removed, as in ArtisanROM)
- Not ported: camera, eden, midas, S Pen air actions, WFD, adaptive refresh rate
- If the screen shows glitches or SurfaceFlinger crashes, try the skiaglthreaded props of exynos9820 miscs
- OWE is on, Bluetooth A2DP SBM is off (the patch is for One UI 8.5, same as S10 and c2q)
- S Pen files come from `b0qxxx`; `dm3qxxx` no longer has them
- The app compaction tweak does not apply to this source firmware, so Samsung's default stays
