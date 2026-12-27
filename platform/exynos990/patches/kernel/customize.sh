# The commits are pinned: the same source always gives the same kernel, and a new push upstream never reaches the phone
# without being reviewed first. KernelSU-Next is a submodule, its commit is recorded in the kernel commit.
KERNEL_REPO="https://github.com/Android-Artisan/android_kernel_samsung_exynos990"
KERNEL_COMMIT="0fc53c9a554ec990732c0cdf9cc9e434a15139dd" # bpf111, 2026-10-28
KSU_COMMIT="c81cdf51c3bb606836c6fc9a7cc858053eb0bc62"
CLANG_URL="https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86/+archive/refs/tags/android-13.0.0_r13/clang-r450784d.tar.gz"

# [
KERNEL_DIR="$OUT_DIR/kernel_tmp-$TARGET_PLATFORM"
KERNEL_IMAGES="$OUT_DIR/kernel-$TARGET_CODENAME-${KERNEL_COMMIT:0:12}"

PREPARE_KERNEL_SOURCE()
{
    if [ ! -d "$KERNEL_DIR/.git" ]; then
        EVAL "git init -q \"$KERNEL_DIR\"" || return 1
        EVAL "git -C \"$KERNEL_DIR\" remote add origin \"$KERNEL_REPO\"" || return 1
    fi

    LOG "- Downloading kernel source (${KERNEL_COMMIT:0:12})"
    EVAL "git -C \"$KERNEL_DIR\" fetch --depth 1 origin \"$KERNEL_COMMIT\"" || return 1
    EVAL "git -C \"$KERNEL_DIR\" checkout -q -f --detach \"$KERNEL_COMMIT\"" || return 1
    EVAL "git -C \"$KERNEL_DIR\" submodule update --init --force --recursive" || return 1

    if [[ "$(git -C "$KERNEL_DIR" rev-parse HEAD)" != "$KERNEL_COMMIT" ]] || \
            [[ "$(git -C "$KERNEL_DIR/KernelSU-Next" rev-parse HEAD)" != "$KSU_COMMIT" ]]; then
        LOGE "The kernel source is not at the pinned commits"
        return 1
    fi

    LOG "- Applying kernelsu-sepolicy-fix.patch"
    EVAL "git -C \"$KERNEL_DIR/KernelSU-Next\" apply \"$MODPATH/kernelsu-sepolicy-fix.patch\"" || return 1

    # build.sh would download this with certificate checks disabled
    if [ ! -f "$KERNEL_DIR/toolchain/clang_14/bin/clang-14" ]; then
        LOG "- Downloading the kernel toolchain"
        EVAL "mkdir -p \"$KERNEL_DIR/toolchain/clang_14\"" || return 1
        EVAL "curl -fL --retry 3 -o \"$KERNEL_DIR/clang.tar.gz\" \"$CLANG_URL\"" || return 1
        EVAL "tar -xzf \"$KERNEL_DIR/clang.tar.gz\" -C \"$KERNEL_DIR/toolchain/clang_14\"" || return 1
        EVAL "rm -f \"$KERNEL_DIR/clang.tar.gz\"" || return 1
    fi
}

BUILD_KERNEL_IMAGES()
{
    PREPARE_KERNEL_SOURCE || return 1

    # env -i: the ROM build variables must not leak into the kernel Makefiles
    LOG "- Building the kernel for $TARGET_CODENAME"
    EVAL "cd \"$KERNEL_DIR\" && env -i HOME=\"$HOME\" PATH=\"$PATH\" ./build.sh -m $TARGET_CODENAME -k y -r n" || return 1
    # The LTE models only need their own device tree overlay
    LOG "- Building the device tree overlay for ${TARGET_CODENAME}lte"
    EVAL "cd \"$KERNEL_DIR\" && env -i HOME=\"$HOME\" PATH=\"$PATH\" ./build.sh -m ${TARGET_CODENAME}lte -k n -r n -d y" || return 1

    EVAL "mkdir -p \"$KERNEL_IMAGES\"" || return 1
    EVAL "cp -f \"$KERNEL_DIR/build/out/$TARGET_CODENAME/boot.img\" \"$KERNEL_IMAGES/boot.img\"" || return 1
    EVAL "cp -f \"$KERNEL_DIR/build/out/$TARGET_CODENAME/dtbo.img\" \"$KERNEL_IMAGES/dtbo.img\"" || return 1
    EVAL "cp -f \"$KERNEL_DIR/build/out/${TARGET_CODENAME}lte/dtbo.img\" \"$KERNEL_IMAGES/dtbo_lte.img\"" || return 1

    # The source, objects and toolchain take several GB that the CI runner needs later
    if [ "$GITHUB_ACTIONS" = "true" ]; then
        EVAL "rm -rf \"$KERNEL_DIR\"" || return 1
    fi
}

# CHECK_KERNEL_IMAGE <file> <magic> <partition size>
CHECK_KERNEL_IMAGE()
{
    local FILE="$WORK_DIR/kernel/$1"

    if [[ "$(xxd -p -l "$((${#2} / 2))" "$FILE")" != "$2" ]]; then
        ABORT "$1 is not a valid image"
    fi
    if [ "$(wc -c < "$FILE")" -gt "$3" ]; then
        ABORT "$1 exceeds the target partition size"
    fi
}
# ]

LOG_STEP_IN "- Adding ArtisanKRNL (${KERNEL_COMMIT:0:12})"

if [ -s "$KERNEL_IMAGES/boot.img" ] && [ -s "$KERNEL_IMAGES/dtbo.img" ] && [ -s "$KERNEL_IMAGES/dtbo_lte.img" ]; then
    LOG "- Using the images already built in ${KERNEL_IMAGES//$SRC_DIR\//}"
else
    BUILD_KERNEL_IMAGES || ABORT "Could not build the kernel"
fi

EVAL "mkdir -p \"$WORK_DIR/kernel\""
for f in "boot.img" "dtbo.img" "dtbo_lte.img"; do
    LOG "- Replacing $f"
    EVAL "cp -f \"$KERNEL_IMAGES/$f\" \"$WORK_DIR/kernel/$f\"" || ABORT "Missing kernel image: $f"
done

CHECK_KERNEL_IMAGE "boot.img" "414e44524f494421" "$TARGET_BOOT_PARTITION_SIZE"
CHECK_KERNEL_IMAGE "dtbo.img" "d7b7ab1e" "$TARGET_DTBO_PARTITION_SIZE"
CHECK_KERNEL_IMAGE "dtbo_lte.img" "d7b7ab1e" "$TARGET_DTBO_LTE_PARTITION_SIZE"
if cmp -s "$WORK_DIR/kernel/dtbo.img" "$WORK_DIR/kernel/dtbo_lte.img"; then
    ABORT "dtbo.img and dtbo_lte.img are the same file"
fi

LOG_STEP_OUT

unset KERNEL_REPO KERNEL_COMMIT KSU_COMMIT CLANG_URL KERNEL_DIR KERNEL_IMAGES f
unset -f PREPARE_KERNEL_SOURCE BUILD_KERNEL_IMAGES CHECK_KERNEL_IMAGE
