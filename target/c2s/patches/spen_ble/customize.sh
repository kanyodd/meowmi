# The system copy is set by ../../sff.sh
FILE="$WORK_DIR/vendor/etc/floating_feature.xml"
KEY="SEC_FLOATING_FEATURE_COMMON_CONFIG_BLE_SPEN_SPEC"

if [ -f "$FILE" ] && grep -q "<$KEY>canvas," "$FILE"; then
    LOG "- Setting the S Pen BLE type in /vendor/etc/floating_feature.xml"
    sed "s|<$KEY>canvas,|<$KEY>builtin,|" "$FILE" > "$FILE.tmp" && cat "$FILE.tmp" > "$FILE" && rm -f "$FILE.tmp" || \
        ABORT "Could not patch vendor/etc/floating_feature.xml"
fi

unset FILE KEY
