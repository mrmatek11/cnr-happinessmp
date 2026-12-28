-- Redzone u klienta: koło na radarze i odliczanie w środku. O wszystkim decyduje serwer.
local blip, key, timed

local function clear()
  if blip then Game.RemoveBlip(blip) end
  blip, key = nil, nil
end

CnR.hear("cnr:redzone", function(x, y, z, radius, msLeft, inside)
  local new = msLeft > 0 and ("%s:%s"):format(x, y) or nil
  if new ~= key then
    clear()
    if new then blip, key = Game.AddBlipForRadius(x + 0.0, y + 0.0, z + 0.0, radius), new end
  end
  if inside and msLeft > 0 then
    timed = true
    CnR.timer("redzone", msLeft)
  elseif timed then
    timed = false
    CnR.timer("redzone", 0)
  end
end)

Events.Subscribe("resourceStop", function(name)
  if name == "cnr" then clear() end
end)

CnR.sends("/redzone", "cnr:redzone:info")
