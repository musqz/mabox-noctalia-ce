#!/usr/bin/env bash
# mb-places-menu against a throwaway home and a stubbed lsblk.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME=$tmp XDG_CONFIG_HOME=$tmp/.config XDG_STATE_HOME=$tmp/.local/state PATH=$tmp/bin:$PATH
fail() { echo "FAIL $1"; exit 1; }

mkdir -p "$tmp/bin" "$tmp/Documents" "$tmp/My \"B&W\" photos" "$tmp/.config/gtk-3.0" "$tmp/.local/share/Trash/files"
data=$XDG_STATE_HOME/noctalia/plugins/data/mabox/places
mkdir -p "$data/quick-profiles"
cat > "$tmp/bin/lsblk" <<'STUB'
#!/usr/bin/env bash
echo '{"blockdevices":[{"name":"/dev/sda","type":"disk","children":[
{"name":"/dev/sda1","type":"part","fstype":"ext4","mountpoint":"/","size":"20G"},
{"name":"/dev/sda2","type":"part","fstype":"vfat","label":"STICK","mountpoint":null,"size":"4G"}]}]}'
STUB
chmod +x "$tmp/bin/lsblk"
printf 'file://%s/My%%20%%22B&W%%22%%20photos\nfile://%s/gone Gone\n' "$tmp" "$tmp" > "$tmp/.config/gtk-3.0/bookmarks"
touch "$tmp/it's a file.txt" "$tmp/notes.txt~" "$tmp/.local/share/Trash/files/old"
printf '<bookmark href="file://%s/it&apos;s%%20a%%20file.txt" modified="2026-01-01">\n<bookmark href="file://%s/notes.txt~" modified="2026-01-02">\n' "$tmp" "$tmp" > "$tmp/.local/share/recently-used.xbel"
printf 'd\t%s/Documents\n' "$tmp" > "$data/quick-profiles/work.list"
printf 'd\t%s/a_b\n' "$tmp" >> "$data/quick-profiles/work.list"; mkdir -p "$tmp/a_b"

"$root/bin/mb-places-menu" project work
"$root/bin/mb-places-menu" | python3 -c '
import shlex, sys, xml.dom.minidom as m
d = m.parseString(sys.stdin.read())
labels = [e.getAttribute("label") for e in d.getElementsByTagName("item") + d.getElementsByTagName("menu")]
commands = [shlex.split(e.getAttribute("command")) for e in d.getElementsByTagName("action")]
ids = [e.getAttribute("id") for e in d.getElementsByTagName("menu")]
assert len(ids) == len(set(ids)), ids
assert "a__b/" in labels, labels
assert any(a.endswith("/a_b") for c in commands for a in c), commands
for want in ("Documents", "Documents/", "Trash (1)", "● work", "○ STICK  4G", "it\x27s a file.txt", "My \"B&W\" photos"):
    assert want in labels, (want, labels)
assert "Gone" not in labels and not any("sda1" in str(c) for c in commands), labels
assert ["mb-places-menu", "mount", "/dev/sda2"] in commands
assert not any("~" in a for c in commands for a in c), commands
assert any(c[:3] == ["mb-places-menu", "run", "xdg-open"] and c[3].endswith("notes.txt%7E") for c in commands), commands
assert any(c[0] == "xdg-open" and c[1].endswith("it\x27s a file.txt") for c in commands)
' || fail "menu"

[[ $("$root/bin/mb-places-menu" run echo 'a%7E%25') == 'a~%' ]] || fail "run does not decode"

# a "~" in a folder name survives the wallpaper and status menus
mkdir -p "$tmp/best~of" "$XDG_STATE_HOME/noctalia/plugins/data/mabox/wallpaper-dirs"
echo "$tmp/best~of" > "$XDG_STATE_HOME/noctalia/plugins/data/mabox/wallpaper-dirs/dirs"
printf '#!/bin/sh\n' > "$tmp/bin/noctalia"; chmod +x "$tmp/bin/noctalia"
out=$("$root/bin/mb-wallpaper-menu")
grep -q "mb-places-menu run mb-wallpaper-dir .*best%7Eof" <<<"$out" || fail "wallpaper ~: $out"
grep -q '<command>[^<]*best~of' <<<"$out" && fail "raw ~ in a command"

echo ok
