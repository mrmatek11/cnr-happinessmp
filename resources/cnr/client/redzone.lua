-- Redzone u klienta: pole na mapie i odliczanie w środku. O wszystkim decyduje serwer.
local RED, ALPHA = 29, 150 -- jedyny żywy czerwony gry (NUMERY.md), mocniejszy niż teren gangu; NIESPRAWDZONE w grze
local blips, key, timed
local fixed = {} -- pola i ikony stałych stref z configu

local function area(x, y, z, radius)
  local r = radius + 0.0
  -- Koła nie widać na dużej mapie (gra właściciela, 31.12), więc jest też pole terenu z trybów sieciowych gry.
  -- Gra bierze lewy górny róg, szerokość i wysokość, nie dwa narożniki z definicji (zrzut mapy, 31.12).
  local ids = { Game.AddBlipForRadius(x + 0.0, y + 0.0, z + 0.0, radius), Game.AddBlipForGangTerritory(x - r, y + r, 2 * r, 2 * r, RED) }
  for _, id in ipairs(ids) do
    Game.ChangeBlipColour(id, RED)
    Game.ChangeBlipAlpha(id, ALPHA)
  end
  return ids
end

local function remove(ids)
  for _, id in ipairs(ids or {}) do Game.RemoveBlip(id) end
end

local function clear()
  remove(blips)
  blips, key = nil, nil
end

CnR.hear("cnr:redzone", function(x, y, z, radius, msLeft, inside)
  local new = msLeft > 0 and ("%s:%s"):format(x, y) or nil
  if new ~= key then
    clear()
    if new then blips, key = area(x, y, z, radius), new end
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
  for _, ids in ipairs(fixed) do remove(ids) end
end)

CnR.sends("/redzone", "cnr:redzone:info", "chat")

Events.Subscribe("scriptInit", function()
  CnR.thread(function()
    while not CnR.spawned do Thread.Pause(500) end
    for i, p in ipairs(Config.redzone.always) do
      fixed[i] = area(p.x, p.y, p.z, p.radius)
      table.insert(fixed[i], CnR.placeBlip(p, Config.redzone.sprite, "rz_" .. p.key))
    end
  end)
end)
