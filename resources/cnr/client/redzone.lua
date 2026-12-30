-- Redzone u klienta: koło na radarze i odliczanie w środku. O wszystkim decyduje serwer.
local RED, ALPHA = 29, 150 -- jedyny żywy czerwony gry (NUMERY.md), mocniejszy niż teren gangu; NIESPRAWDZONE w grze
local blip, key, timed
local fixed = {} -- koła stałych stref z configu

local function area(x, y, z, radius)
  local id = Game.AddBlipForRadius(x + 0.0, y + 0.0, z + 0.0, radius)
  Game.ChangeBlipColour(id, RED)
  Game.ChangeBlipAlpha(id, ALPHA)
  return id
end

local function clear()
  if blip then Game.RemoveBlip(blip) end
  blip, key = nil, nil
end

CnR.hear("cnr:redzone", function(x, y, z, radius, msLeft, inside)
  local new = msLeft > 0 and ("%s:%s"):format(x, y) or nil
  if new ~= key then
    clear()
    if new then blip, key = area(x, y, z, radius), new end
  end
  if inside and msLeft > 0 then
    timed = true
    CnR.timer("redzone", msLeft)
  elseif timed then
    timed = false
    CnR.timer("redzone", 0)
  end
end)

CnR.onStop(function()
  clear()
  for _, id in ipairs(fixed) do Game.RemoveBlip(id) end
end)

CnR.sends("/redzone", "cnr:redzone:info", "chat")

Events.Subscribe("scriptInit", function()
  CnR.thread(function()
    while not CnR.spawned do Thread.Pause(500) end
    for i, p in ipairs(Config.redzone.always) do
      fixed[2 * i - 1] = area(p.x, p.y, p.z, p.radius)
      fixed[2 * i] = CnR.placeBlip(p, Config.redzone.sprite, "rz_" .. p.key)
    end
  end)
end)
