-- Znaczniki członków ekipy i komendy. Wszystko rozstrzyga serwer.
local SPRITE = 6  -- "Player"
local COLOUR = 2  -- numer koloru z gry, inny niż kolory gwiazdek; NIESPRAWDZONY w grze

local seen = {}   -- ID członka -> kiedy ostatnio przyszła pozycja

local function drop(id)
  seen[id] = nil
  CnR.unmark("party" .. id)
end

CnR.hear("cnr:party", function(id, _, x, y, z, active)
  if not active then return drop(id) end
  seen[id] = System.GetTime()
  CnR.marker("party" .. id, x, y, z, SPRITE, false, COLOUR)
end)

Events.Subscribe("scriptInit", function()
  Thread.Create(function()
    while true do
      -- serwer milczy o kimś (stara pozycja, zgubione zdarzenie): znacznik nie może kłamać
      for id, at in pairs(seen) do
        if System.GetTime() - at > 3 * Config.party.broadcast then drop(id) end
      end
      Thread.Pause(1000)
    end
  end)
end)

local function withTarget(command, event, usage)
  CnR.command(command, function(arg)
    local target = math.tointeger(tonumber(arg))
    if not target then return CnR.show(usage) end
    Events.CallRemote(event, { target })
  end)
end

withTarget("/invite", "cnr:party:invite", "party_usage_invite")
withTarget("/kick", "cnr:party:kick", "party_usage_kick")
CnR.command("/accept", function() Events.CallRemote("cnr:party:accept", {}) end)
CnR.command("/leave", function() Events.CallRemote("cnr:party:leave", {}) end)
CnR.command("/p", function(...)
  local text = table.concat({ ... }, " ")
  if text == "" then return CnR.show("party_usage_chat") end
  Events.CallRemote("cnr:party:chat", { text })
end)
