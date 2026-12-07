--!nonstrict
-- Sys-info-graph options that Noctalia's widget window cannot offer: a font chooser and the parts in two columns.
local M = {}

local PARTS = {
  { "system", "System" }, { "packages", "Packages" }, { "time", "Time" }, { "processor", "Processor" },
  { "gpu", "GPU" }, { "memory", "Memory" }, { "processes", "Processes" },
  { "diskio", "Disk I/O" }, { "filesystem", "Filesystem" },
}

local open = false
local note = nil
-- The list just written, until the state file has it.
local pending = nil

local SET_CMD = 'v=$1; shift; rc=0; for id in "$@"; do noctalia msg config-set "desktop_widgets.widget.$id.settings.hide" "\\"$v\\"" >/dev/null || rc=1; done; exit $rc'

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

local function hidden(kind)
  local list = unquote(kind.settings.hide)
  if pending == list then
    pending = nil
  elseif pending then
    list = pending
  end
  local set = {}
  for word in string.gmatch(list, "%a+") do
    set[word] = true
  end
  return set
end

local function toggle(kind, set, key, title, render)
  local on = not set[key]
  return ui.row({ key = "sg-" .. key, gap = 8, align = "center", flexGrow = 1 }, {
    ui.toggle({ key = "sg-t-" .. key .. (on and "1" or "0"), checked = on, onChange = function()
      set[key] = on or nil
      local words = {}
      for _, part in ipairs(PARTS) do
        if set[part[1]] then
          table.insert(words, part[1])
        end
      end
      pending = table.concat(words, " ")
      noctalia.runAsync({ "sh", "-c", SET_CMD, "sh", pending, table.unpack(kind.ids) }, function(r)
        note = nil
        if r.exitCode ~= nil and r.exitCode ~= 0 then
          pending = nil
          note = "Could not change the setting"
        end
        render()
      end)
      render()
    end }),
    ui.label({ text = title, color = "on_surface" }),
  })
end

local function fontRow(kind, pinned)
  local current = unquote(kind.settings.font)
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

function M.rows(kind, render, pinned)
  local rows = { ui.button({ key = "sg-fold", text = "Sys-info-graph", glyph = open and "chevron-down" or "chevron-right", variant = "outline", controlSize = "sm", contentAlign = "start", tooltip = "Font and parts of the widget", onClick = function()
    open = not open
    render()
  end }) }
  if not open then
    return rows
  end
  table.insert(rows, fontRow(kind, pinned))
  local set = hidden(kind)
  local half = math.ceil(#PARTS / 2)
  for i = 1, half do
    local a, b = PARTS[i], PARTS[i + half]
    table.insert(rows, ui.row({ key = "sg-row" .. i, gap = 12 }, {
      toggle(kind, set, a[1], a[2], render),
      b and toggle(kind, set, b[1], b[2], render) or ui.box({ flexGrow = 1 }),
    }))
  end
  if note then
    table.insert(rows, ui.label({ text = note, color = "error", fontSize = 12 }))
  end
  return rows
end

return M
