#!/usr/bin/env bash
# mb-default-apps against a throwaway home and app folders.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME=$tmp XDG_CONFIG_HOME=$tmp/config XDG_DATA_HOME=$tmp/local XDG_DATA_DIRS=$tmp/usr XDG_CONFIG_DIRS=$tmp/etc
da=$root/bin/mb-default-apps
fail() { echo "FAIL $1"; exit 1; }
app() { # dir id name types [extra line]
    mkdir -p "$1/applications"
    printf '[Desktop Entry]\nType=Application\nName=%s\nMimeType=%s\n%s\n[Desktop Action new]\nName=Other\n' "$3" "$4" "${5-}" > "$1/applications/$2.desktop"
}
app "$tmp/usr" gthumb gThumb 'image/png;image/jpeg;'
app "$tmp/usr" pix Pix 'image/png;image/webp;'
app "$tmp/usr" annot 'Annotator' 'image/png;' 'NoDisplay=true'
app "$tmp/usr" gone Gone 'image/png;'
app "$tmp/local" gone Gone 'image/png;' 'Hidden=true'
app "$tmp/usr" geany Geany 'text/plain;'
ln -s "$tmp/missing.desktop" "$tmp/usr/applications/dangling.desktop"
mkdir -p "$tmp/config"
printf '[Default Applications]\nimage/png=viewnior.desktop;pix.desktop;\ntext/plain=viewnior.desktop;\n\n[Added Associations]\ntext/plain=geany.desktop;\n' > "$tmp/config/mimeapps.list"

line() { "$da" list | grep "^$1|"; }
[[ $(line image) == 'image|Images|pix.desktop|annot.desktop=Annotator;gthumb.desktop=gThumb;pix.desktop=Pix' ]] || fail "image list: $(line image)"
[[ $(line text) == 'text|Text|!viewnior.desktop|geany.desktop=Geany' ]] || fail "missing app: $(line text)"
[[ $(line pdf) == 'pdf|PDF||' ]] || fail "empty kind: $(line pdf)"
[[ $("$da" list | wc -l) -ge 10 ]] || fail "kinds"

"$da" set image gthumb.desktop
[[ $(line image) == 'image|Images|gthumb.desktop|'* ]] || fail "set image: $(line image)"
# only the types gthumb opens, other sections and the blank line stay
expect=$'[Default Applications]\nimage/png=gthumb.desktop;\ntext/plain=viewnior.desktop;\nimage/jpeg=gthumb.desktop;\n\n[Added Associations]\ntext/plain=geany.desktop;'
[[ $(<"$tmp/config/mimeapps.list") == "$expect" ]] || fail "file: $(<"$tmp/config/mimeapps.list")"
"$da" set image gthumb.desktop
[[ $(<"$tmp/config/mimeapps.list") == "$expect" ]] || fail "set twice"

"$da" set image gone.desktop 2>/dev/null && fail "hidden app set"
"$da" set nope gthumb.desktop 2>/dev/null && fail "unknown kind"
"$da" set image '../x.desktop' 2>/dev/null && fail "bad id"

# no file yet
rm "$tmp/config/mimeapps.list"
"$da" set text geany.desktop
[[ $(<"$tmp/config/mimeapps.list") == $'[Default Applications]\ntext/plain=geany.desktop;' ]] || fail "new file: $(<"$tmp/config/mimeapps.list")"
echo "default-apps: ok"
