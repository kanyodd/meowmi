# shellcheck disable=SC2034
SKIPUNZIP=1

ADD_TO_WORK_DIR "$MODPATH/files" "system" "system/fonts/GoogleSans.ttf" 0 0 644 "u:object_r:system_file:s0"

for XML in font_fallback.xml fonts.xml fonts_additional.xml; do
    FILE="$WORK_DIR/system/system/etc/$XML"
    [ -f "$FILE" ] || ABORT "Missing system/etc/$XML"

    LOG "- Setting Google Sans in /system/etc/$XML"
    if ! { awk -f "$MODPATH/fonts.awk" "$FILE" > "$FILE.tmp" && cat "$FILE.tmp" > "$FILE"; }; then
        ABORT "Could not patch system/etc/$XML"
    fi
    rm -f "$FILE.tmp"
    grep -q "GoogleSans.ttf" "$FILE" || ABORT "No font was replaced in system/etc/$XML"
done

unset XML FILE
