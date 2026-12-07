--!nonstrict
-- Sys-info-graph options that Noctalia's widget window cannot offer: a font chooser and the parts in columns.
local M = {}

-- Each group lists its rows of chips.
local GROUPS = {
  { "System", { { { "system", "System" }, { "packages", "Packages" } }, { { "time", "Time" } } } },
  { "Hardware", { { { "processor", "Processor" }, { "gpu", "GPU" } }, { { "memory", "Memory" }, { "processes", "Processes" } } } },
  { "Network & disks", { { { "network", "Network" }, { "diskio", "Disk I/O" } }, { { "filesystem", "Filesystem" } } } },
}
local THREADS = { "threads", "CPU threads" }

local open = false
local note = nil
-- Values just written, until the state file has them.
local pending = {}
-- The font name on screen: the dialog runs detached, so the panel has to watch for the new one.
local shownId, shownFont = nil, nil
local drives = nil

local SET_CMD = 'k=$1; v=$2; shift 2; rc=0; for id in "$@"; do noctalia msg config-set "desktop_widgets.widget.$id.settings.$k" "$v" >/dev/null || rc=1; done; exit $rc'

-- Runs detached: the panel closes for the dialog.
local FONT_CMD = [[
font=$1; shift
if [ "$font" = pick ]; then
  out=$(yad --font --separate-output --title="Sys-info-graph font") || exit 0
  font=$(printf '%s' "${out%%|*}" | tr -d '"\\')
fi
for id in "$@"; do noctalia msg config-set "desktop_widgets.widget.$id.settings.font" "\"$font\""; done
]]

local function unquote(value)
  return string.match(value or "", "^['\"](.*)['\"]$") or ""
end

local function current(kind, key, saved)
  if pending[key] == saved then
    pending[key] = nil
  end
  if pending[key] ~= nil then
    return pending[key]
  end
  return saved
end

local function write(kind, key, value, toml, render)
  pending[key] = value
  noctalia.runAsync({ "sh", "-c", SET_CMD, "sh", key, toml, table.unpack(kind.ids) }, function(r)
    note = nil
    if r.exitCode ~= nil and r.exitCode ~= 0 then
      pending[key] = nil
      note = "Could not change the setting"
    end
    render()
  end)
  render()
end

-- Filled is on, outlined is off. The state is in the key: a reused button keeps its old border.
local function chip(key, title, on, onClick, tooltip)
  return ui.button({ key = "sg-c-" .. key .. (on and "1" or "0"), text = title, variant = on and "primary" or "outline", controlSize = "sm", flexGrow = 1, tooltip = tooltip, onClick = onClick })
end

local function partSwitch(kind, hidden, part, render)
  local key, title = part[1], part[2]
  return chip(key, title, not hidden[key], function()
    hidden[key] = (not hidden[key]) or nil
    local words = {}
    for word in pairs(hidden) do
      table.insert(words, word)
    end
    table.sort(words)
    local list = table.concat(words, " ")
    write(kind, "hide", list, '"' .. list .. '"', render)
  end)
end

local function heading(text)
  return ui.label({ text = text, color = "primary", fontSize = 12, fontWeight = "bold" })
end

local function fontRow(kind, pinned)
  local current = unquote(kind.settings.font)
  shownId, shownFont = kind.ids[1], kind.settings.font
  local function run(font)
    if not pinned and font == "pick" then
      panel.close()
    end
    noctalia.runAsync({ "setsid", "-f", "sh", "-c", FONT_CMD, "sh", font, table.unpack(kind.ids) })
  end
  return ui.row({ key = "sg-font", gap = 6, align = "center" }, {
    ui.label({ text = "Font: " .. (current ~= "" and current or "shell font"), flexGrow = 1, color = "on_surface", maxLines = 1 }),
    ui.button({ key = "sg-font-pick", glyph = "typography", text = "Choose", variant = "outline", controlSize = "sm", onClick = function() run("pick") end }),
    ui.button({ key = "sg-font-reset", glyph = "restore", variant = "ghost", controlSize = "sm", tooltip = "Back to the shell font", onClick = function() run("") end }),
  })
end

-- True once when the saved font differs from the shown one.
function M.changed()
  if not open or not shownId then
    return false
  end
  local base = noctalia.getenv("XDG_STATE_HOME")
  if not base or base == "" then
    base = (noctalia.getenv("HOME") or "") .. "/.local/state"
  end
  local text = noctalia.readFile(base .. "/noctalia/settings.toml") or ""
  local _, from = string.find(text, "[desktop_widgets.widget." .. shownId .. ".settings]", 1, true)
  if not from then
    return false
  end
  local to = string.find(text, "\n%s*%[", from) or #text
  local font = string.match(string.sub(text, from, to), "\n%s*font%s*=%s*([^\n]-)%s*\n")
  if font == shownFont then
    return false
  end
  shownFont = font
  return true
end

-- Chips for the "disks" setting: the system disk (empty), all, or any set of names.
local function diskRows(kind, render)
  local value = current(kind, "disks", unquote(kind.settings.disks))
  local picked = {}
  for word in string.gmatch(value, "[%w]+") do
    picked[word] = true
  end
  local function set(list)
    write(kind, "disks", list, '"' .. list .. '"', render)
  end
  local chips = {
    chip("disk-system", "System", value == "", function() set("") end, "The disk that holds /"),
    chip("disk-all", "All", picked.all == true, function() set("all") end),
  }
  for _, name in ipairs(drives or {}) do
    table.insert(chips, chip("disk-" .. name, name, picked[name] == true, function()
      picked.all = nil
      picked[name] = (not picked[name]) or nil
      local words = {}
      for word in pairs(picked) do
        table.insert(words, word)
      end
      table.sort(words)
      set(table.concat(words, " "))
    end))
  end
  local rows = { heading("Disk I/O disks") }
  for i = 1, #chips, 3 do
    table.insert(rows, ui.row({ key = "sg-disks" .. i, gap = 6 }, { table.unpack(chips, i, math.min(i + 2, #chips)) }))
  end
  return rows
end

local function loadDrives(render)
  drives = {}
  noctalia.runAsync("lsblk -dn -e 7 -o NAME,TYPE | awk '$2 == \"disk\" {print $1}'", function(r)
    for name in string.gmatch(r.stdout or "", "%S+") do
      table.insert(drives, name)
    end
    render()
  end)
end

function M.rows(kind, render, pinned)
  local rows = { ui.button({ key = "sg-fold", text = "Sys-info-graph", glyph = open and "chevron-down" or "chevron-right", variant = "outline", controlSize = "sm", contentAlign = "start", tooltip = "Font, parts and views of the widget", onClick = function()
    open = not open
    render()
  end }) }
  if not open then
    drives = nil
    return rows
  end
  if not drives then
    loadDrives(render)
  end
  local hidden = {}
  for word in string.gmatch(current(kind, "hide", unquote(kind.settings.hide)), "%a+") do
    hidden[word] = true
  end
  local private = current(kind, "private", kind.settings.private == "true")
  local card = { fontRow(kind, pinned), ui.separator({ color = "outline_variant" }) }
  for _, group in ipairs(GROUPS) do
    table.insert(card, heading(group[1]))
    for i, parts in ipairs(group[2]) do
      local chips = {}
      for _, part in ipairs(parts) do
        table.insert(chips, partSwitch(kind, hidden, part, render))
      end
      table.insert(card, ui.row({ key = "sg-r-" .. group[1] .. i, gap = 6 }, chips))
    end
  end
  table.insert(card, ui.separator({ color = "outline_variant" }))
  table.insert(card, heading("View"))
  table.insert(card, ui.row({ key = "sg-view", gap = 6 }, {
    partSwitch(kind, hidden, THREADS, render),
    chip("private", "Private info", private, function()
      write(kind, "private", not private, tostring(not private), render)
    end, "Show IP, MAC and DNS addresses in the Network part"),
  }))
  if not hidden.diskio then
    for _, row in ipairs(diskRows(kind, render)) do
      table.insert(card, row)
    end
  end
  if note then
    table.insert(card, ui.label({ text = note, color = "error", fontSize = 12 }))
  end
  table.insert(rows, ui.column({ key = "sg-card", gap = 8, padding = 10, radius = 8, border = "outline_variant", borderWidth = 1 }, card))
  return rows
end

return M
