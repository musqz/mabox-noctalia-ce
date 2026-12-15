--!nonstrict
-- Default apps card: the app that opens each kind of file or link (mb-default-apps writes ~/.config/mimeapps.list).
local M = {}

M.kinds = nil
local busy = false

function M.probe(render)
  if busy then
    return
  end
  busy = true
  noctalia.runAsync({ "mb-default-apps", "list" }, function(r)
    busy = false
    local kinds = {}
    for l in string.gmatch(r.stdout or "", "[^\n]+") do
      local id, label, cur, opts = string.match(l, "^([^|]*)|([^|]*)|([^|]*)|(.*)$")
      if id then
        local apps = {}
        for a in string.gmatch(opts, "[^;]+") do
          local app, name = string.match(a, "^([^=]+)=(.*)$")
          if app then
            table.insert(apps, { id = app, name = name })
          end
        end
        table.insert(kinds, { id = id, label = label, cur = cur, apps = apps })
      end
    end
    M.kinds = kinds
    render()
  end)
end

local function set(k, app, render)
  k.cur = app
  noctalia.runAsync({ "mb-default-apps", "set", k.id, app }, function(r)
    if r.exitCode ~= nil and r.exitCode ~= 0 then
      noctalia.notify("Default apps", noctalia.string.trim(r.stderr or "Could not set " .. app))
    end
    M.probe(render)
  end)
end

local function kindRow(k, render)
  -- a default that is missing or not set comes first, as a choice that changes nothing
  local names, ids = {}, {}
  local missing = string.match(k.cur, "^!(.+)%.desktop$")
  if missing then
    table.insert(names, missing .. " (not installed)")
    table.insert(ids, false)
  elseif k.cur == "" then
    table.insert(names, "Not set")
    table.insert(ids, false)
  end
  local sel = 0
  for _, a in ipairs(k.apps) do
    table.insert(names, a.name)
    table.insert(ids, a.id)
    if a.id == k.cur then
      sel = #names - 1
    end
  end
  local control
  if #k.apps == 0 then
    control = ui.label({ text = missing and (missing .. " (not installed)") or "No app installed", color = missing and "error" or "on_surface_variant" })
  else
    control = ui.select({
      key = "da-" .. k.id .. "-" .. k.cur .. "-" .. #names,
      width = 230,
      options = names,
      selectedIndex = sel,
      onChange = function(idx)
        local app = ids[(tonumber(idx) or 0) + 1]
        if app and app ~= k.cur then
          set(k, app, render)
        end
      end,
    })
  end
  return ui.row({ gap = 8, align = "center" }, {
    ui.label({ text = k.label, flexGrow = 1, color = missing and "error" or nil, tooltip = missing and "The default app is not installed: the system picks one" or nil }),
    control,
  })
end

function M.rows(render)
  if not M.kinds then
    M.probe(render)
    return { ui.label({ text = "Looking for apps…", color = "on_surface_variant", fontSize = 12 }) }
  end
  local out = {}
  for _, k in ipairs(M.kinds) do
    table.insert(out, kindRow(k, render))
  end
  table.insert(out, ui.label({ text = "Every other type: Tools → default apps (mimeapps.list).", color = "on_surface_variant", fontSize = 12 }))
  return out
end

return M
