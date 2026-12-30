-- Stan miejsc jest wspólny dla wszystkich, nawet gdy nikt nie widzi parkingu.
local cfg, empty = Config.patrol, {}

local function sync(id, place, now)
  local mask = 0
  for i, spot in ipairs(place.patrol) do
    if (empty[spot] or 0) > now then mask = mask | (1 << (i - 1)) end
  end
  for _, p in pairs(CnR.players) do
    if p.role == "cop" or CnR.near(p, place, cfg.sync) then
      p.patrol = p.patrol or {}
      if p.patrol[id] ~= mask then
        p.patrol[id] = mask
        CnR.send(p, "cnr:patrol:empty", id, mask)
      end
    elseif p.patrol then
      p.patrol[id] = nil
    end
  end
end

CnR.every(Config.pos.interval, function()
  local now = System.GetTime()
  for id, place in ipairs(Config.places) do
    if place.kind == "police" and not place.disabled and place.patrol then sync(id, place, now) end
  end
end)

CnR.on("cnr:patrol:take", { CnR.int(1, #Config.places), CnR.int(1) },
  { role = "cop", alive = true }, function(p, id, i)
    local place = Config.places[id]
    local spot = place.patrol and place.patrol[i]
    local pos = CnR.position(p)
    if place.kind ~= "police" or place.disabled or not spot or not p.onFoot or not pos or not CnR.byBay(pos, spot) then return end
    local now = System.GetTime()
    if (empty[spot] or 0) > now then return CnR.say(p, "wait") end
    local car = spot.car
    if CnR.rankOf(p) < car.level then return CnR.say(p, "low_rank", car.level) end
    if p.carCall or now < (p.cooldowns.carWreck or 0) or not CnR.ready(p, "car", Config.carCooldown) then return CnR.say(p, "wait") end
    empty[spot] = now + cfg.respawn
    p.patrolTake = { id = id, spot = spot, till = empty[spot] }
    sync(id, place, now)
    CnR.send(p, "cnr:car:spawn", car.model, -1, "", -1, -1, -1, -1, -1, CnR.carIssue(p), id, i)
    CnR.did(p, "car")
  end)

-- Klient nie postawił auta (zajęte miejsce, śmierć, brak modelu): miejsce znów wolne, następna próba po chwili.
CnR.on("cnr:patrol:failed", {}, {}, function(p)
  local take, now = p.patrolTake, System.GetTime()
  p.patrolTake = nil
  if not take or empty[take.spot] ~= take.till then return end
  empty[take.spot] = nil
  p.cooldowns.car = now + cfg.retry
  sync(take.id, Config.places[take.id], now)
end)
