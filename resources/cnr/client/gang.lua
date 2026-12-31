-- Tereny gangów na mapie i komendy gangu. O wszystkim decyduje serwer.
local ALPHA = 110 -- przezroczystość koła; NIESPRAWDZONA w grze
local MAP_ALPHA = 150 -- koło i pole członka gangu jak w redzone.lua; NIESPRAWDZONE w grze

local blips = {} -- numer miejsca -> lista blipów (koło, pole, ikona)

local function drop(id)
  for _, blip in ipairs(blips[id] or {}) do Game.RemoveBlip(blip) end
  blips[id] = nil
end

CnR.hear("cnr:turf", function(id, x, y, z, radius, colour, mode)
  drop(id)
  if radius <= 0 then return end
  local member = mode and mode > 0
  local ids = { Game.AddBlipForRadius(x + 0.0, y + 0.0, z + 0.0, radius) }
  if member then
    local r = math.max(radius, Config.gang.turf.mapRadius) + 0.0
    ids[#ids + 1] = Game.AddBlipForGangTerritory(x - r, y + r, 2 * r, 2 * r, colour)
  end
  for _, blip in ipairs(ids) do
    Game.ChangeBlipColour(blip, colour)
    Game.ChangeBlipAlpha(blip, member and MAP_ALPHA or ALPHA)
  end
  if member then
    local key = mode == 2 and "turf_blip_own" or "turf_blip_take"
    local text = CnR.t(CnR.lang, key, CnR.t(CnR.lang, "turf_" .. id))
    ids[#ids + 1] = CnR.placeBlip({ x = x, y = y, z = z }, Config.gang.turf.sprite, nil, text)
  end
  blips[id] = ids
end)

CnR.hear("cnr:turf:timer", function(msLeft) CnR.timer("turf", msLeft) end)

CnR.onStop(function()
  for id in pairs(blips) do drop(id) end
end)

local modes = { [""] = "chat", top = "top", turfs = "turfs" }
local plain = { accept = "cnr:gang:accept", leave = "cnr:gang:leave" }
local member = { kick = true, promote = true, demote = true, boss = true }

CnR.command("/gang", function(action, ...)
  action = action or ""
  local words = { ... }
  local rest, number = table.concat(words, " "), math.tointeger(tonumber(words[1]))
  if modes[action] then
    Events.CallRemote("cnr:gang", { modes[action] })
  elseif plain[action] then
    Events.CallRemote(plain[action], {})
  elseif member[action] and rest ~= "" then
    Events.CallRemote("cnr:gang:member", { rest, action })
  elseif action == "invite" and number then
    Events.CallRemote("cnr:gang:invite", { number })
  elseif (action == "deposit" or action == "withdraw") and number then
    Events.CallRemote("cnr:gang:bank", { action, number })
  elseif action == "disband" then
    Events.CallRemote("cnr:gang:disband", { words[1] or "?" }) -- zły tag: serwer powie, jak potwierdzić
  elseif action == "create" then
    local keys = {}
    for i, c in ipairs(Config.gang.colours) do
      keys[i] = c.key
      if words[3] and (words[2] == c.key or words[2] == CnR.t(CnR.lang, "gang_colour_" .. c.key)) then
        return Events.CallRemote("cnr:gang:create", { table.concat(words, " ", 3), words[1], c.key })
      end
    end
    CnR.show("gang_usage_create", table.concat(keys, ", "))
  else
    CnR.show("help_gang")
  end
end)

CnR.command("/g", function(...)
  local text = table.concat({ ... }, " ")
  if text == "" then return CnR.show("gang_usage_chat") end
  Events.CallRemote("cnr:gang:chat", { text })
end)
