--!nonstrict
-- Default apps card: the app that opens each kind of file or link (mb-default-apps writes ~/.config/mimeapps.list).
local M = {}

M.kinds = nil
M.open = nil
M.info = false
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
      if id and id ~= "*" then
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

-- setsid: runAsync ends a long command, which closed the file dialog; poll until the dialog is gone.
local function waitPick(render)
  noctalia.runAsync({ "sh", "-c", "sleep 2; pgrep -f '[C]hoose an app' >/dev/null && echo busy" }, function(r)
    if string.find(r.stdout or "", "busy", 1, true) then
      waitPick(render)
    else
      M.probe(render)
    end
  end)
end

local function pick(k, render)
  noctalia.runAsync({ "setsid", "-f", "sh", "-c", 'mb-default-apps pick "$1" || notify-send -a Configs "Default apps" "Could not set the app"', "sh", k.id })
  waitPick(render)
end

local function kindRow(k, render)
  local curName = "Not set"
  for _, a in ipairs(k.apps) do
    if a.id == k.cur then
      curName = a.name
    end
  end
  local items = { ui.label({ text = k.label, fontSize = 12 }) }
  local open = M.open == k.id
  table.insert(items, ui.button({
    key = "da-" .. k.id,
    text = curName,
    glyph = open and "chevron-up" or "chevron-down",
    variant = "outline",
    controlSize = "sm",
    onClick = function()
      M.open = M.open ~= k.id and k.id or nil
      render()
    end,
  }))
  if open then
    for _, a in ipairs(k.apps) do
      table.insert(items, ui.button({
        key = "da-" .. k.id .. "-" .. a.id,
        text = a.name,
        glyph = a.id == k.cur and "check" or nil,
        variant = "ghost",
        controlSize = "sm",
        onClick = function()
          M.open = nil
          if a.id ~= k.cur then
            set(k, a.id, render)
          else
            render()
          end
        end,
      }))
    end
    if #k.apps == 0 then
      table.insert(items, ui.label({ text = "No app lists this type.", color = "on_surface_variant", fontSize = 12 }))
    end
    table.insert(items, ui.button({
      key = "da-" .. k.id .. "-browse",
      text = "Browse…",
      variant = "ghost",
      controlSize = "sm",
      onClick = function()
        M.open = nil
        pick(k, render)
      end,
    }))
  end
  return ui.column({ gap = 2 }, items)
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
  table.insert(out, ui.button({
    key = "da-info",
    text = "Other file types",
    glyph = M.info and "chevron-up" or "chevron-down",
    variant = "ghost",
    controlSize = "sm",
    onClick = function()
      M.info = not M.info
      render()
    end,
  }))
  if M.info then
    table.insert(out, ui.label({ text = "Types not listed here: open Tools → default apps further down in this panel and edit mimeapps.list.", color = "on_surface_variant", fontSize = 12 }))
  end
  return out
end

return M
