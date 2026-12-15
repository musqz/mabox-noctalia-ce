--!nonstrict
-- Panels card: where the Mabox panels open (mb-panels writes the Noctalia state file).
local M = {}

-- id, icon, tooltip; icons because text does not fit seven buttons in the pinned panel
local CHOICES = {
  { "bar", "layout-navbar", "On the bar" },
  { "top", "arrow-up", "Top, in the middle" },
  { "top-right", "arrow-up-right", "Top right" },
  { "left", "arrow-left", "Left edge, in the middle" },
  { "right", "arrow-right", "Right edge, in the middle" },
  { "bottom-left", "arrow-down-left", "Bottom left" },
  { "bottom", "arrow-down", "Bottom, in the middle" },
  { "bottom-right", "arrow-down-right", "Bottom right" },
}
local DEFAULT = "default"

M.panels = nil
M.mode = ""
M.bars = {}
M.anchor = ""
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
      noctalia.runAsync({ "mb-panels", "bars" }, function(b)
        local lines = {}
        for l in string.gmatch(b.stdout or "", "[^\n]+") do
          table.insert(lines, l)
        end
        M.anchor = table.remove(lines) or ""
        M.bars = {}
        for _, l in ipairs(lines) do
          local name, edge = string.match(l, "^([^|]*)|(.*)$")
          if name then
            table.insert(M.bars, { name = name, edge = edge })
          end
        end
        render()
      end)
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
  local btns = {}
  for _, c in ipairs(CHOICES) do
    local on = p.choice == c[1]
    table.insert(btns, ui.button({
      key = "pp-" .. p.plugin .. "-" .. p.panel .. "-" .. c[1] .. (on and "1" or "0"),
      glyph = c[2],
      variant = on and "primary" or "outline",
      controlSize = "sm",
      flexGrow = 1,
      tooltip = c[3],
      onClick = function()
        if not on then
          p.choice = c[1]
          run({ "mb-panels", "set-one", p.plugin, p.panel, c[1] }, render)
        end
      end,
    }))
  end
  return ui.column({ gap = 4 }, {
    ui.label({ text = p.label, color = "on_surface" }),
    ui.row({ gap = 4 }, btns),
  })
end

function M.rows(render)
  if not M.panels then
    M.probe(render)
    return { ui.label({ text = "Looking for panels…", color = "on_surface_variant", fontSize = 12 }) }
  end
  local btns = {}
  for _, c in ipairs(CHOICES) do
    local on = M.mode == c[1]
    table.insert(btns, ui.button({
      key = "pp-all-" .. c[1] .. (on and "1" or "0"),
      glyph = c[2],
      variant = on and "primary" or "outline",
      controlSize = "sm",
      flexGrow = 1,
      tooltip = "Every Mabox panel: " .. string.lower(string.sub(c[3], 1, 1)) .. string.sub(c[3], 2),
      onClick = function()
        if not on then
          run({ "mb-panels", "set", c[1] }, render)
        end
      end,
    }))
  end
  local out = {}
  if #M.bars > 1 then
    local bb = {}
    for _, b in ipairs(M.bars) do
      local on = M.anchor == b.name
      table.insert(bb, ui.button({
        key = "pp-bar-" .. b.name .. (on and "1" or "0"),
        text = b.name,
        variant = on and "primary" or "outline",
        controlSize = "sm",
        flexGrow = 1,
        tooltip = "Panels on the bar open at the " .. b.edge .. " bar",
        onClick = function()
          if not on then
            M.anchor = b.name
            run({ "mb-panels", "set-bar", b.name }, render)
          end
        end,
      }))
    end
    table.insert(out, ui.label({ text = "Panels on the bar attach to", color = "on_surface_variant", fontSize = 12 }))
    table.insert(out, ui.row({ gap = 4 }, bb))
  end
  for _, w in ipairs({
    ui.label({ text = "All panels", color = "on_surface_variant", fontSize = 12 }),
    ui.row({ gap = 4 }, btns),
    ui.button({
      key = "pp-all-default" .. (M.mode == DEFAULT and "1" or "0"),
      text = "Default",
      variant = M.mode == DEFAULT and "primary" or "outline",
      controlSize = "sm",
      tooltip = "Floating panels at the top, the others on the bar",
      onClick = function()
        if M.mode ~= DEFAULT then
          run({ "mb-panels", "set", DEFAULT }, render)
        end
      end,
    }),
  }) do
    table.insert(out, w)
  end
  for _, p in ipairs(M.panels) do
    table.insert(out, panelRow(p, render))
  end
  return out
end

return M
