# The stock Mali driver imports the gralloc P010 format as packed Y210, which crashes apps playing HDR video.
# One instruction is changed: mov w10,#16 (Y210) -> mov w10,#17 (P010), 0A028052 -> 2A028052.
# The offset is only valid for these exact files, so anything else stops the build.
MALI="$WORK_DIR/vendor/lib64/egl/libGLES_mali.so"
GRALLOC="$WORK_DIR/vendor/lib64/hw/gralloc.exynos990.so"
MALI_ORIG=9ce9377713c7e25290685ab025db5a898eb29db0d9677ce1ca476d32161d682f
MALI_FIXED=8a9ff1d037f62bd68d51d5c311b0a13975ee978be793e35a86c01a65f0d2cd2a
GRALLOC_SHA=1dd0cd1c9d20b224f63f780bfc647f828203e3fb2b5654172aa6d86aed9b70e7
OFFSET=8508932

[ "$(sha256sum "$GRALLOC" | cut -d " " -f 1)" = "$GRALLOC_SHA" ] || ABORT "Unknown gralloc.exynos990.so"

case "$(sha256sum "$MALI" | cut -d " " -f 1)" in
    "$MALI_FIXED")
        LOG "- The Mali driver is already patched"
        ;;
    "$MALI_ORIG")
        LOG "- Patching the P010 import in libGLES_mali.so"
        printf '\052' | dd of="$MALI" bs=1 seek="$OFFSET" count=1 conv=notrunc 2> /dev/null
        [ "$(sha256sum "$MALI" | cut -d " " -f 1)" = "$MALI_FIXED" ] || ABORT "The patched Mali driver failed its checksum"
        ;;
    *)
        ABORT "Unknown libGLES_mali.so"
        ;;
esac

unset MALI GRALLOC MALI_ORIG MALI_FIXED GRALLOC_SHA OFFSET
