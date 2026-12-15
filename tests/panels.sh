#!/usr/bin/env bash
# mb-panels against a throwaway state file and two fake plugins.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/state/noctalia" "$tmp/plugins/a" "$tmp/plugins/b"
printf '#!/bin/sh\nexit 1\n' > "$tmp/bin/noctalia"
chmod +x "$tmp/bin/noctalia"
export PATH=$tmp/bin:$PATH XDG_STATE_HOME=$tmp/state MB_PLUGINS=$tmp/plugins
printf 'id = "mabox/a"\nname = "Alpha"\n[[panel]]\nid = "main"\nplacement = "attached"\n' > "$tmp/plugins/a/plugin.toml"
printf 'id = "mabox/b"\nname = "Beta"\n[[panel]]\nid = "wide"\nplacement = "floating"\nposition = "top_center"\n[[panel]]\nid = "wide-keep"\nplacement = "floating"\nposition = "top_center"\n' > "$tmp/plugins/b/plugin.toml"
printf '[shell]\nx = 1\n\n[plugin_settings."mabox/a"]\nmain_layer = "overlay"\n\n[other]\ny = 2' > "$tmp/state/noctalia/settings.toml"
mp=$root/bin/mb-panels
fail() { echo "FAIL $1"; exit 1; }

[[ $("$mp" get) == default ]] || fail "start: $("$mp" get)"
[[ $("$mp" list) == $'mabox/a|main|Alpha|bar\nmabox/b|wide|Beta · wide|top' ]] || fail "list: $("$mp" list)"

"$mp" set left
[[ $("$mp" get) == left ]] || fail "left"
f=$tmp/state/noctalia/settings.toml
grep -q '^main_layer = "overlay"' "$f" || fail "other key lost"
grep -q '^\[other\]' "$f" || fail "other table lost"
[[ $(grep -c 'center_left' "$f") == 3 ]] || fail "keep copy: $(grep -c center_left "$f")"
"$mp" set right
[[ $("$mp" get) == right ]] || fail "right"
"$mp" set default
[[ $("$mp" get) == default ]] || fail "back to default"

"$mp" set-one mabox/b wide bottom
[[ $("$mp" list | tail -1) == 'mabox/b|wide|Beta · wide|bottom' ]] || fail "set-one"
[[ $("$mp" get) == mixed ]] || fail "mixed"
grep -q '^wide-keep_position = "bottom_center"' "$f" || fail "keep follows"
"$mp" set-one mabox/b wide-keep left 2>/dev/null && fail "keep copy set directly"
"$mp" set-one mabox/b wide nope 2>/dev/null && fail "bad choice"
python3 -c "import sys, tomllib; tomllib.load(open(sys.argv[1], 'rb'))" "$f" || fail "invalid toml"
echo "panels: ok"
