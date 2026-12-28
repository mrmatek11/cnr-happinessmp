-- Rezerwujemy cały skład, bez zgłoszeń strat od klienta.
local cfg, patrols = Config.bots, {}
local peds, cars = 0, 0

local function copNear(target, now)
  for _, p in pairs(CnR.players) do
    if p.account and p.role == "cop" and not p.dead and not CnR.jailed(p)
      and now - p.movedAt < Config.police.afk and CnR.near(p, target, Config.police.chaseDistance) then
      return true
    end
  end
  return false
end

local function withdraw(p)
  local old = cfg.levels[p.botLevel]
  if not old then return end
  peds, cars = peds - old.peds, cars - old.cars
  p.botLevel = nil
  if p.hitBy then p.hitBy.patrol = true end
  CnR.send(p, "cnr:bots", 0, false)
end

local function reset(p)
  withdraw(p)
  patrols[p] = nil
end
CnR.onReset(reset)

if Config.dev then
  CnR.on("cnr:dev:bots", { CnR.int(0, #cfg.levels) }, { role = "civ", alive = true }, function(p, level)
    if p.stars > 0 then return end
    reset(p)
    if level > 0 then patrols[p] = { test = level } end
  end)
end

local function update(p, now)
  local s = patrols[p]
  if not p.account or p.role ~= "civ" or p.dead or CnR.jailed(p)
    or (p.stars == 0 and not (s and s.test)) then return reset(p) end
  if s and s.test and p.stars > 0 then reset(p); s = nil end
  s = s or {}
  patrols[p] = s

  if not CnR.position(p) or (not s.test and copNear(p, now)) then
    if p.botLevel then s.retry = true end
    s.since = nil
    return withdraw(p)
  end
  s.since = s.since or now
  if not s.test and now - s.since < (s.retry and cfg.retry or cfg.delay) then return end

  local level = s.test or p.stars
  local changed = level ~= p.botLevel
  if changed then
    local old, new = cfg.levels[p.botLevel], cfg.levels[level]
    local np = peds + new.peds - (old and old.peds or 0)
    local nc = cars + new.cars - (old and old.cars or 0)
    -- Przy braku miejsc pozostaje słabszy patrol.
    if np <= cfg.maxPeds and nc <= cfg.maxCars then
      peds, cars, p.botLevel = np, nc, level
      if not old then s.wave = now end
      if level == 1 then CnR.say(p, "bots_warning") end
    else
      changed = false
    end
  end
  if not p.botLevel then return end
  local refill = now >= s.wave
  if changed or refill or now >= s.renew then
    CnR.send(p, "cnr:bots", p.botLevel, refill)
    s.renew = now + cfg.renew
    if refill then s.wave = now + cfg.wave end
  end
end

CnR.every(Config.tick, function()
  local now = System.GetTime()
  for _, p in pairs(CnR.players) do update(p, now) end
end)
