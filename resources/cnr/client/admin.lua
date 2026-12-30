-- Komendy administratora i zmiana hasła. O tym, czy wolno, decyduje serwer.
local seen            -- ostatnie dane panelu; dostaje je tylko administrator
local mutedUntil = 0

CnR.command("/password", function(old, new, extra)
  if not new or extra then return CnR.show("password_usage") end
  Events.CallRemote("cnr:password", { old, new })
end)

CnR.hear("cnr:ui", function(name, data)
  if name == "admin" then seen = data end
end)

local numbered = { ban = true, mute = true } -- dni bana, minuty wyciszenia

CnR.command("/admin", function(action, who, ...)
  if action == "car" then
    if not seen then return end
    local key = who and who:lower()
    if Config.cars[key] and not ... then
      return Events.CallRemote("cnr:test", { "car", Player.GetServerID(Game.GetPlayerId()), key, 0 })
    end
    for _, group in ipairs(Config.carGroups) do
      local keys = {}
      for name, car in pairs(Config.cars) do
        if car.group == group then keys[#keys + 1] = name end
      end
      table.sort(keys)
      CnR.chat(CnR.t(CnR.lang, "ui_" .. group) .. ": " .. table.concat(keys, ", "))
    end
    return
  end
  if not who then
    CnR.show("admin_usage")
    for _, p in ipairs(seen and seen.players or {}) do CnR.chat(("%d: %s"):format(p.id, p.name)) end
    return
  end
  local words, amount = { ... }, 0
  if numbered[action] then
    amount = math.tointeger(tonumber(table.remove(words, 1)))
    if not amount then return CnR.show("admin_usage") end
  end
  Events.CallRemote("cnr:admin", { action, who, amount, table.concat(words, " ") })
end)

CnR.hear("cnr:mute", function(ms) mutedUntil = System.GetTime() + ms end)

-- zwykły czat nie przechodzi przez skrypt serwera, więc wycisza go klient gracza
Events.Subscribe("chatSubmit", function(text)
  local left = mutedUntil - System.GetTime()
  if left <= 0 or text:sub(1, 1) == "/" then return end
  Events.Cancel()
  CnR.show("muted", math.ceil(left / 60000))
end)
