--!nonstrict
-- Sys-info-graph desktop widget: dense system overview. A part that is switched off is neither drawn nor collected.

local TICK_MS = 2000
local PAD = 10

local fs = require("./lib/fs.luau")

local sys, pkg, mem = {}, {}, {}
local updates = { list = {}, unchecked = false }
local ram = nil
local ticks = 0

local SYSTEM_CMD = [[
[ -r /etc/lsb-release ] && . /etc/lsb-release
printf 'distro\t%s\n' "$DISTRIB_DESCRIPTION"
printf 'kernel\t%s\n' "$(uname -r)"
printf 'arch\t%s\n' "$(uname -m)"
printf 'host\t%s\n' "$(uname -n)"
printf 'user\t%s\n' "$(id -un)"
printf 'desktop\t%s\n' "${XDG_CURRENT_DESKTOP%%:*}"
printf 'session\t%s\n' "$XDG_SESSION_TYPE"
printf 'boot\t%s\n' "$(date -d "$(uptime -s)" '+%x %H:%M')"
]]

-- Update counts come from the lists mb-updates-ce keeps.
local PKG_CMD = [[
printf 'pkgs\t%s\n' "$(pacman -Qq | wc -l)"
last=$(grep -F 'starting full system upgrade' /var/log/pacman.log | tail -n1 | cut -c2-11)
[ -n "$last" ] && printf 'upgraded\t%s\n' "$(date -d "$last" +%x)"
if [ -d "/usr/lib/modules/$(uname -r)" ]; then printf 'reboot\tnot required\n'; else printf 'reboot\trequired\n'; fi
d="${XDG_RUNTIME_DIR:-/tmp}/mb-updates"
[ -d "$d" ] || printf 'unchecked\t1\n'
for s in repo aur flatpak snap npm pipx; do printf 'upd\t%s %s\n' "$s" "$(cat "$d/$s" 2>/dev/null | grep -c .)"; done
]]

local MEM_CMD = [[udevadm info -p /sys/devices/virtual/dmi/id 2>/dev/null | grep '^E: MEMORY_DEVICE_']]

local function on(key)
  return noctalia.getConfig(key) ~= false
end

local function fields(text)
  local out = {}
  for key, value in string.gmatch(text or "", "([%a]+)\t([^\n]*)") do
    out[key] = value
  end
  return out
end

local function loadSystem()
  noctalia.runAsync(SYSTEM_CMD, function(r)
    sys = fields(r.stdout)
  end)
end

local function loadPackages()
  noctalia.runAsync(PKG_CMD, function(r)
    pkg = fields(r.stdout)
    local u = { list = {}, unchecked = pkg.unchecked ~= nil }
    for name, n in string.gmatch(r.stdout or "", "upd\t(%S+) (%d+)") do
      table.insert(u.list, { name = name, n = tonumber(n) or 0 })
    end
    updates = u
  end)
end

local function loadModules()
  noctalia.runAsync(MEM_CMD, function(r)
    local slots = {}
    for i, key, value in string.gmatch(r.stdout or "", "MEMORY_DEVICE_(%d+)_([%u_]+)=([^\n]*)") do
      local n = tonumber(i) + 1
      slots[n] = slots[n] or {}
      slots[n][key] = value
    end
    local out = {}
    for n = 1, 64 do
      local s = slots[n]
      local bytes = s and tonumber(s.SIZE)
      if bytes and bytes > 0 then
        local locator = s.LOCATOR or tostring(n)
        table.insert(out, {
          name = string.match(locator, "DIMM[_ ]?(%w+)$") or locator,
          gb = math.floor(bytes / 2 ^ 30 + 0.5),
          speed = tonumber(s.CONFIGURED_SPEED_MTS or s.SPEED_MTS),
          type = s.TYPE,
        })
      end
    end
    mem = out
  end)
end

local function label(text, color, props)
  props = props or {}
  props.text = text
  props.color = color or "on_surface"
  props.fontSize = props.fontSize or fs(11)
  props.maxLines = 1
  local font = noctalia.getConfig("font")
  if type(font) == "string" and font ~= "" then
    props.fontFamily = font
  end
  return ui.label(props)
end

local function width()
  return math.max(260, math.min(700, tonumber(noctalia.getConfig("width")) or 360))
end

local function header(glyph, title)
  return ui.row({ gap = 6, align = "center" }, {
    ui.glyph({ name = glyph, size = fs(15), color = "primary" }),
    label(title, "on_surface", { fontSize = fs(12), fontWeight = "bold" }),
    ui.box({ flexGrow = 1, height = 1, fill = "primary/0.6" }),
  })
end

local function subheader(title, note)
  return ui.row({ gap = 6, align = "center" }, {
    label("▾ " .. title, "primary", { fontSize = fs(9) }),
    ui.box({ flexGrow = 1, height = 1, fill = "outline_variant" }),
    label(note or "", "on_surface_variant", { fontSize = fs(9) }),
  })
end

-- A label ignores `width`, so the key column is a fixed-width row around it.
local function keyCell(text)
  return ui.row({ width = fs(66) }, { label(text, "on_surface_variant") })
end

-- One tree line: a left pair and an optional right pair whose value is right-aligned.
local function line(branch, key, value, key2, value2, color2)
  local inner = width() - 2 * PAD
  local left = key2 and math.floor(inner * 0.62) or inner
  local cells = {
    ui.row({ gap = 4, width = left }, {
      label(branch, "outline"),
      keyCell(key),
      label(value or "", "on_surface", { flexGrow = 1 }),
    }),
  }
  if key2 then
    table.insert(cells, ui.row({ gap = 4, flexGrow = 1 }, {
      label(key2, "on_surface_variant"),
      label(value2 or "", color2 or "on_surface", { flexGrow = 1, textAlign = "end" }),
    }))
  end
  return ui.row({ gap = 0 }, cells)
end

local function bar(pct)
  return ui.row({ gap = 6, align = "center" }, {
    ui.progress({ progress = pct / 100, fill = "primary", track = "surface_variant", height = fs(8), radius = 2, flexGrow = 1 }),
    label(string.format("%d%%", pct), "on_surface", { width = fs(30), textAlign = "end" }),
  })
end

local function uptime()
  local secs = tonumber(string.match(noctalia.readFile("/proc/uptime") or "", "^(%d+)")) or 0
  local d, h, m, s = secs // 86400, (secs % 86400) // 3600, (secs % 3600) // 60, secs % 60
  if d > 0 then
    return string.format("%dd %dh %dm", d, h, m)
  end
  return string.format("%dh %02dm %02ds", h, m, s)
end

local function updatesText()
  if updates.unchecked then
    return "not checked yet", "on_surface_variant"
  end
  local total, parts = 0, {}
  for _, u in ipairs(updates.list) do
    total += u.n
    if u.n > 0 then
      table.insert(parts, u.n .. " " .. u.name)
    end
  end
  if total == 0 then
    return "0", "on_surface"
  end
  return total .. " (" .. table.concat(parts, ", ") .. ")", "tertiary"
end

local function information(body)
  if not (on("system") or on("packages") or on("time")) then
    return
  end
  table.insert(body, header("info-circle", "SYSTEM INFORMATION"))
  if on("system") then
    table.insert(body, subheader("SYSTEM"))
    table.insert(body, line("├", "System:", sys.distro))
    table.insert(body, line("├", "Kernel:", sys.kernel, "Arch:", sys.arch))
    table.insert(body, line("├", "Host:", sys.host, "User:", sys.user))
    table.insert(body, line("└", "Desktop:", sys.desktop, "Session:", sys.session))
  end
  if on("packages") then
    local utext, ucolor = updatesText()
    table.insert(body, subheader("PACKAGES"))
    table.insert(body, line("├", "Packages:", pkg.pkgs and (pkg.pkgs .. " (pacman)")))
    table.insert(body, ui.row({ gap = 4 }, {
      label("├", "outline"),
      keyCell("Updates:"),
      label(utext, ucolor, { flexGrow = 1 }),
    }))
    table.insert(body, line("└", "Reboot:", pkg.reboot, "Upgraded:", pkg.upgraded))
  end
  if on("time") then
    table.insert(body, subheader("TIME"))
    table.insert(body, line("└", "Uptime:", uptime(), "Start:", sys.boot))
  end
end

local function memory(body)
  if not on("memory") then
    return
  end
  if #body > 0 then
    table.insert(body, ui.box({ height = fs(6) }))
  end
  table.insert(body, header("stack-2", "MEMORY"))
  if ram then
    table.insert(body, ui.row({ gap = 6 }, {
      label("RAM", "on_surface_variant", { flexGrow = 1 }),
      label(string.format("%.2f GiB / %.1f GiB", ram.usedMb / 1024, ram.totalMb / 1024)),
    }))
    table.insert(body, bar(math.floor(ram.usagePercent + 0.5)))
  end
  if #mem == 0 then
    return
  end
  local first = mem[1]
  local kind = (first.type or "RAM") .. (first.speed and ("-" .. first.speed) or "")
  local total = 0
  for _, m in ipairs(mem) do
    total += m.gb
  end
  table.insert(body, subheader(kind, #mem .. " modules · " .. total .. " GB"))
  for i, m in ipairs(mem) do
    table.insert(body, line(i == #mem and "└" or "├", m.name .. ":", m.gb .. " GB", "", m.speed and (m.speed .. " MT/s")))
  end
end

local function render()
  local body = {}
  information(body)
  memory(body)

  desktopWidget.render(ui.column({
    gap = 2,
    padding = PAD,
    width = width(),
    fill = "surface/0.85",
    radius = math.max(0, math.min(32, tonumber(noctalia.getConfig("radius")) or 8)),
    border = "outline",
    borderWidth = 1,
  }, body))
end

local function load(now)
  -- every ~10 min for what rarely changes, every minute for packages
  if now or ticks % 300 == 0 then
    if on("system") or on("time") then
      loadSystem()
    end
    if on("memory") then
      loadModules()
    end
  end
  if (now or ticks % 30 == 0) and on("packages") then
    loadPackages()
  end
end

function update()
  if on("memory") then
    local s = noctalia.systemStats()
    ram = s and s.ram or ram
  end
  load(false)
  ticks += 1
  render()
end

function onConfigChanged()
  load(true)
  render()
end

noctalia.setUpdateInterval(TICK_MS)
desktopWidget.setWantsSecondTicks(false)
render()
