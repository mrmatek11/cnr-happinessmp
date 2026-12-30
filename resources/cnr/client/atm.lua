-- Bankomaty: ikony na mapie, koło, klawisz akcji i szukanie nowych (tylko u administratora).
local cfg, atms, blips = Config.atm, {}, {}
local admin, nearest, stopped = false, nil, false
for _, p in ipairs(Config.places) do
  if p.kind == "point" then atms[#atms + 1] = p end
end

CnR.hear("cnr:ui", function(name) if name == "admin" then admin = true end end) -- te dane dostaje tylko administrator
CnR.hear("cnr:atms", function(list)
  for _, a in pairs(list) do atms[#atms + 1] = { x = a.x + 0.0, y = a.y + 0.0, z = a.z + 0.0 } end
end)

function CnR.nearestAtm() return nearest end

CnR.addAction(function()
  local id, char = CnR.me()
  if not nearest or CnR.state.role ~= "civ" or Game.IsPlayerDead(id) or Game.IsCharInAnyCar(char)
    or CnR.distance(CnR.here(), nearest) > cfg.talk then return end
  return { text = CnR.t(CnR.lang, "atm_use"), run = function() CnR.openMenu("atm") end }
end)

-- Gra mówi tylko, czy w kuli jest taki obiekt. Dzielimy kulę na 27 mniejszych, aż zostanie sam bankomat.
local function locate(at, model)
  local r = cfg.range + 0.0
  while r > cfg.exact do
    local step, found = r * 2 / 3, nil
    r = r * 0.58 -- połowa przekątnej sześcianu o boku step
    for i = 0, 26 do
      local x, y, z = at.x + (i % 3 - 1) * step, at.y + (i // 3 % 3 - 1) * step, at.z + (i // 9 - 1) * step
      if Game.DoesObjectOfTypeExistAtCoords(x, y, z, r, model) then
        found = { x = x, y = y, z = z }
        break
      end
    end
    if not found then return end
    at = found
  end
  return at
end

local function scan(me)
  if nearest and CnR.distance(me, nearest) < cfg.range * 2 then return end -- obok znanego drugiego nie dopisujemy
  for _, name in ipairs(cfg.models) do
    local model = Game.GetHashKey(name)
    if Game.DoesObjectOfTypeExistAtCoords(me.x, me.y, me.z, cfg.range + 0.0, model) then
      local at = locate(me, model)
      if at then return Events.CallRemote("cnr:atm:found", { at.x, at.y, at.z }) end
    end
  end
end

local function find(me)
  local best, bestDist = nil, math.huge
  for i, atm in ipairs(atms) do
    if not blips[i] then
      blips[i] = CnR.placeBlip(atm, cfg.sprite, "atm")
    end
    local d = CnR.distance(me, atm)
    if d < bestDist and not atm.disabled then best, bestDist = atm, d end
  end
  nearest = best
  return bestDist
end

CnR.onStop(function()
  stopped = true
  for _, blip in pairs(blips) do Game.RemoveBlip(blip) end
end)

Events.Subscribe("scriptInit", function()
  CnR.loop(function()
    local nextStep, near = 0, false
    while not stopped do
      local now = System.GetTime()
      if CnR.spawned and now >= nextStep then
        nextStep = now + cfg.step
        local me = CnR.here()
        near = find(me) <= Config.markers.distance
        if admin then scan(me) end
      end
      if near and not CnR.menu then
        local c = Config.markers.colours.bank
        Game.DrawCheckpoint(nearest.x + 0.0, nearest.y + 0.0, nearest.z - 1.0, 1.0, c[1], c[2], c[3])
        if CnR.distance(CnR.here(), nearest) <= Config.markers.text then
          CnR.placeLabel(nearest, "atm", CnR.state.role == "civ" and CnR.keyHint("atm_use") or nil, c)
        end
      end
      Thread.Pause(near and 0 or 250)
    end
  end)
end)
