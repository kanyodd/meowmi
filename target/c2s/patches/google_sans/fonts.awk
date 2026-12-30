# Points the upright fonts of the sans-serif, sec, sec-no-flip and Thai families at GoogleSans.ttf.
# Italic and serif entries stay. Google Sans only has the wght (400-700) axis of the ones the stock fonts use
function convert(block,    weight) {
    if (block !~ /(Roboto-Regular|RobotoStatic-Regular|OneUISans-VF|NotoSansThai(UI)?-(Regular|Bold))\.ttf/) return block
    if (block ~ /fallbackFor/ || block ~ /style="italic"/) return block
    sub(/(Roboto-Regular|RobotoStatic-Regular|OneUISans-VF|NotoSansThai(UI)?-(Regular|Bold))\.ttf/, "GoogleSans.ttf", block)
    gsub(/[ \t\n]+postScriptName="[^"]*"/, "", block)
    gsub(/[ \t\n]*<axis tag="(ital|wdth)"[^>]*>/, "", block)
    sub(/supportedAxes="wght,ital"/, "supportedAxes=\"wght\"", block)
    # A static weight of a Thai family needs its place on the variable axis
    if (block !~ /supportedAxes|tag="wght"/ && match(block, /weight="[0-9]+"/)) {
        weight = substr(block, RSTART + 8, RLENGTH - 9)
        sub(/<\/font>/, "<axis tag=\"wght\" stylevalue=\"" weight "\"/></font>", block)
    }
    return block
}
{ text = text $0 "\n" }
END {
    while (match(text, /<family[ \t\n>]/)) {
        printf "%s", substr(text, 1, RSTART - 1)
        text = substr(text, RSTART)
        end = index(text, "</family>")
        family = substr(text, 1, end + 8)
        text = substr(text, end + 9)
        head = substr(family, 1, index(family, ">"))
        if (head ~ /name="(sans-serif|sec|sec-no-flip)"/ || head ~ /lang="und-Thai"/) {
            out = ""
            while (match(family, /<font[ \t\n]/)) {
                out = out substr(family, 1, RSTART - 1)
                family = substr(family, RSTART)
                close_at = index(family, "</font>")
                out = out convert(substr(family, 1, close_at + 6))
                family = substr(family, close_at + 7)
            }
            family = out family
        }
        printf "%s", family
    }
    printf "%s", text
}
