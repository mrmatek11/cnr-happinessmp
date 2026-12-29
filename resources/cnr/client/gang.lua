-- Tereny gangów na mapie i komendy gangu. O wszystkim decyduje serwer.
local ALPHA = 110 -- przezroczystość pola na mapie; NIESPRAWDZONA w grze

local blips = {} -- numer miejsca -> blip

local function drop(id)
  if blips[id] then Game.RemoveBlip(blips[id]) end
  blips[id] = nil
end

CnR.hear("cnr:turf", function(id, x, y, z, radius, colour)
  drop(id)
  if radius <= 0 then return end
  local blip = Game.AddBlipForRadius(x + 0.0, y + 0.0, z + 0.0, radius)
  Game.ChangeBlipColour(blip, colour)
  Game.ChangeBlipAlpha(blip, ALPHA)
  blips[id] = blip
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
