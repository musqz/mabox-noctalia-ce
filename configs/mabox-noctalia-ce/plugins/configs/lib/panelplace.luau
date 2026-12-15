--!nonstrict
-- Panel position card: where the Mabox panels open (mb-panels writes the Noctalia state file).
local M = {}

local CHOICES = {
  { "bar", "On the bar" },
  { "top", "Top" },
  { "top-left", "Top left" },
  { "top-right", "Top right" },
  { "left", "Left" },
  { "right", "Right" },
  { "bottom", "Bottom" },
}
local ALL = { { "center", "Default" }, { "left", "Left" }, { "right", "Right" } }

M.panels = nil
M.mode = ""
local perOpen = false
local busy = false

function M.probe(render)
  if busy then
    return
  end
  busy = true
  noctalia.runAsync({ "mb-panels", "get" }, function(g)
    M.mode = noctalia.string.trim(g.stdout or "")
    noctalia.runAsync({ "mb-panels", "list" }, function(r)
      busy = false
      local panels = {}
      for l in string.gmatch(r.stdout or "", "[^\n]+") do
        local plugin, panel, label, choice = string.match(l, "^([^|]*)|([^|]*)|([^|]*)|(.*)$")
        if plugin then
          table.insert(panels, { plugin = plugin, panel = panel, label = label, choice = choice })
        end
      end
      M.panels = panels
      render()
    end)
  end)
end

local function run(args, render)
  if busy then
    return
  end
  busy = true
  noctalia.runAsync(args, function(r)
    busy = false
    if r.exitCode ~= nil and r.exitCode ~= 0 then
      noctalia.notify("Panel position", noctalia.string.trim(r.stderr or "Could not move the panels"))
    end
    M.probe(render)
  end)
end

local function panelRow(p, render)
  local names, ids, sel = {}, {}, 0
  local known = false
  for _, c in ipairs(CHOICES) do
    if c[1] == p.choice then
      known = true
    end
  end
  if not known then
    table.insert(names, p.choice)
    table.insert(ids, false)
  end
  for _, c in ipairs(CHOICES) do
    table.insert(names, c[2])
    table.insert(ids, c[1])
    if c[1] == p.choice then
      sel = #names - 1
    end
  end
  return ui.row({ gap = 8, align = "center" }, {
    ui.label({ text = p.label, flexGrow = 1 }),
    ui.select({
      key = "pp-" .. p.plugin .. "-" .. p.panel .. "-" .. p.choice,
      width = 150,
      options = names,
      selectedIndex = sel,
      onChange = function(idx)
        local c = ids[(tonumber(idx) or 0) + 1]
        if c and c ~= p.choice then
          p.choice = c
          run({ "mb-panels", "set-one", p.plugin, p.panel, c }, render)
        end
      end,
    }),
  })
end

function M.rows(render)
  if not M.panels then
    M.probe(render)
    return { ui.label({ text = "Looking for panels…", color = "on_surface_variant", fontSize = 12 }) }
  end
  local btns = {}
  for _, a in ipairs(ALL) do
    local on = M.mode == a[1]
    table.insert(btns, ui.button({
      key = "pp-all-" .. a[1] .. (on and "1" or "0"),
      text = a[2],
      variant = on and "primary" or "outline",
      controlSize = "sm",
      flexGrow = 1,
      tooltip = a[1] == "center" and "Floating panels at the top, the others on the bar" or "Every Mabox panel floats at the " .. a[1] .. " edge",
      onClick = function()
        if not on then
          run({ "mb-panels", "set", a[1] }, render)
        end
      end,
    }))
  end
  local out = {
    ui.label({ text = "Where the Mabox panels open", color = "on_surface_variant", fontSize = 12 }),
    ui.row({ gap = 6 }, btns),
  }
  if M.mode == "mixed" then
    table.insert(out, ui.label({ text = "Set per panel", color = "on_surface_variant", fontSize = 12 }))
  end
  table.insert(out, ui.button({
    key = "pp-per",
    text = "Per panel",
    glyph = perOpen and "chevron-down" or "chevron-right",
    variant = "ghost",
    controlSize = "sm",
    contentAlign = "start",
    onClick = function()
      perOpen = not perOpen
      render()
    end,
  }))
  if perOpen then
    for _, p in ipairs(M.panels) do
      table.insert(out, panelRow(p, render))
    end
  end
  return out
end

return M
