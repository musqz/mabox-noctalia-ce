--!nonstrict
-- Solid panels on a transparent bar: the Mabox panels read a flag file, the three Noctalia panels that hang on the bar get a floating placement.
local M = {}

local note = nil
local busy = false

local function stateDir()
  local base = noctalia.getenv("XDG_STATE_HOME")
  if not base or base == "" then
    base = noctalia.getenv("HOME") .. "/.local/state"
  end
  return base
end

local function isOn()
  return noctalia.readFile(stateDir() .. "/mabox-noctalia-ce/solid-panels") ~= nil
end

-- True while a bar that is on has a background opacity below 1.
local function transparentBar()
  local name, enabled, opacity = nil, true, 1
  local function check()
    return name and enabled and opacity < 1
  end
  for line in string.gmatch(noctalia.readFile(stateDir() .. "/noctalia/settings.toml") or "", "[^\n]+") do
    local h = string.match(line, "^%s*%[([^%]]+)%]%s*$")
    if h then
      if check() then
        return true
      end
      name, enabled, opacity = string.match(h, "^bar%.([%w_%-]+)$"), true, 1
    elseif name then
      local k, v = string.match(line, "^%s*([%w_]+)%s*=%s*(.-)%s*$")
      if k == "enabled" then
        enabled = v ~= "false"
      elseif k == "background_opacity" then
        opacity = tonumber(v) or 1
      end
    end
  end
  return check() and true or false
end

-- The card is shown on a transparent bar, and while the switch is on so it can always be turned off.
function M.visible()
  return isOn() or transparentBar()
end

-- On: remember each placement in the flag file, then set it to floating. Off: put the remembered values back.
local SCRIPT = [[f=$1; on=$2
keys="control_center_placement wallpaper_placement session_placement"
rc=0
if [ "$on" = on ]; then
  mkdir -p "$(dirname "$f")" && : > "$f" || exit 1
  for k in $keys; do
    echo "$k=$(noctalia msg config-get "shell.panel.$k" 2>/dev/null | tr -d "'\"")" >> "$f"
    noctalia msg config-set "shell.panel.$k" '"floating"' >/dev/null || rc=1
  done
else
  for k in $keys; do
    o=$(sed -n "s/^$k=//p" "$f" 2>/dev/null)
    noctalia msg config-set "shell.panel.$k" "\"${o:-attached}\"" >/dev/null || rc=1
  done
  rm -f "$f"
fi
exit $rc]]

local function set(on, render)
  if busy then
    return
  end
  busy = true
  noctalia.runAsync({ "sh", "-c", SCRIPT, "sh", stateDir() .. "/mabox-noctalia-ce/solid-panels", on and "on" or "off" }, function(r)
    busy = false
    note = nil
    if r.exitCode ~= nil and r.exitCode ~= 0 then
      note = "Could not change the panels"
    end
    render()
  end)
end

function M.rows(render)
  local on = isOn()
  return {
    ui.label({ text = "Panels hang on the bar: a transparent bar makes them transparent. Solid keeps them filled. Applies the next time a panel opens.", color = "on_surface_variant", fontSize = 12, maxLines = 4 }),
    ui.row({ gap = 8, align = "center" }, {
      ui.toggle({ key = "sp-t" .. (on and "1" or "0"), checked = on, onChange = function() set(not on, render) end }),
      ui.label({ text = "Solid panels", color = on and "primary" or "on_surface" }),
    }),
    note and ui.label({ text = note, color = "error", fontSize = 12 }) or ui.box({ height = 0 }),
  }
end

return M
