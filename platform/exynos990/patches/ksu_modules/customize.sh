# shellcheck disable=SC2034
SKIPUNZIP=1

# KernelSU normally appends these triggers to init.rc from the kernel. On Android 17 it finds init.rc but the text is
# never added, so ksud does not run and modules stay pending forever. Remove this if the kernel hook gets fixed,
# otherwise every stage runs twice.
ADD_TO_WORK_DIR "$MODPATH/files" "system" "system/etc/init/unica.kernelsu.rc" \
    0 0 644 "u:object_r:system_file:s0"
