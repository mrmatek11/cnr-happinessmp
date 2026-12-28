-- Fale bandytów. Bandytów ma tylko klient gracza, więc serwer płaci wyłącznie za czas przeżyty w kole,
-- mierzony z przyjętych pozycji i stanu rannego. "Fala wybita" od klienta tylko przyspiesza, do level.min.
local cfg = Config.waves
local event -- miejsce ogłoszone przez reżysera: { x, y, z, endsAt, joined = konto -> true }

local function used()
  local n = 0
  for _, p in pairs(CnR.players) do n = n + (p.waves and p.waves.count or 0) end
  return n
end

local function free(p)
  return p.account and p.role == "civ" and p.stars == 0 and not p.dead and not CnR.jailed(p)
    and not p.job and not p.rob
end

local function send(p, now)
  local r = p.waves
  r.renew = now + cfg.renew
  local active = r.count > 0
  CnR.send(p, "cnr:waves", active and r.wave or r.wave + 1, r.count, r.x, r.y, r.z,
    math.floor((active and r.startedAt + cfg.levels[r.wave].time or r.breakUntil) - now))
end

local function finish(p, key)
  local r = p.waves
  p.waves = nil
  -- bez wypłaty tylko krótka przerwa: kto przez przypadek wszedł w koło, nie traci na długo
  p.cooldowns.waves = System.GetTime() + (r.earned > 0 and cfg.cooldown or cfg.retry)
  CnR.send(p, "cnr:waves", 0, 0, 0, 0, 0, 0)
  CnR.say(p, key, r.earned)
  return r
end

local function begin(p, at, now)
  if used() >= cfg.maxPeds then return false end
  p.waves = { x = at.x, y = at.y, z = at.z, wave = 0, count = 0, earned = 0, last = p.pos,
    breakUntil = now + cfg.prep }
  CnR.say(p, "waves_start", #cfg.levels, cfg.radius)
  send(p, now)
  return true
end

CnR.on("cnr:waves", {}, { role = "civ", alive = true }, function(p)
  local now = System.GetTime()
  if p.waves then return CnR.say(p, "waves_running") end
  if p.stars > 0 then return CnR.say(p, "job_wanted") end
  if CnR.occupied(p) then return end
  if now < (p.cooldowns.waves or 0) then return CnR.say(p, "wait") end
  if not begin(p, p.pos, now) then CnR.say(p, "waves_full") end
end)

CnR.on("cnr:waves:clear", { CnR.int(1, #cfg.levels) }, { role = "civ", alive = true }, function(p, wave)
  local r = p.waves
  if r and r.count > 0 and r.wave == wave then r.cleared = true end
end)

-- police.lua: strzały i pobicia zgłoszone przez uczestnika w kole to walka z bandytami
function CnR.wavesSafe(p, kind)
  return p.waves ~= nil and (kind == "shooting" or kind == "assault") and CnR.near(p, p.waves, cfg.radius)
end

CnR.onReset(function(p)
  if not p.waves then return end
  local r = finish(p, "waves_over")
  -- zapłata za fale zostaje także po szpitalu (medic.lua)
  if p.dead then p.keptLoot = math.min(p.loot, r.earned) end
end)

local function complete(p, r, level, now)
  -- kto nie chodził, ten nie grał
  if r.moved < cfg.move then return finish(p, "waves_idle") end
  local bonus = CnR.bonus(p, "waves")
  local pay, xp = math.floor(level.pay * bonus), math.floor(level.xp * bonus)
  p.loot, r.earned = p.loot + pay, r.earned + pay
  CnR.sendState(p)
  CnR.addXp(p, xp)
  CnR.say(p, "waves_paid", r.wave, pay, xp)
  if r.wave == #cfg.levels then return finish(p, "waves_done") end
  r.count, r.breakUntil = 0, now + cfg.pause
  send(p, now)
end

local function update(p, now)
  local r = p.waves
  if not free(p) then return finish(p, "waves_over") end
  if not CnR.near(p, r, cfg.radius) then return finish(p, "waves_left") end
  -- liczy się tylko droga przebyta pieszo (w aucie można stać i krążyć bez walki)
  if p.pos ~= r.last then
    if r.moved and p.onFoot then r.moved = r.moved + CnR.distance(r.last, p.pos) end
    r.last = p.pos
  end
  if r.count == 0 then
    if now < r.breakUntil then
      if now >= r.renew then send(p, now) end
      return
    end
    local level = cfg.levels[r.wave + 1]
    local count = math.min(level.peds, cfg.maxPeds - used())
    if count <= 0 then -- limit zajęty przez innych: czekamy
      r.breakUntil = now + cfg.renew
      return send(p, now)
    end
    r.wave, r.count, r.startedAt, r.moved, r.cleared = r.wave + 1, count, now, 0, nil
    CnR.say(p, "waves_wave", r.wave, #cfg.levels)
    return send(p, now)
  end
  local level, elapsed = cfg.levels[r.wave], now - r.startedAt
  if elapsed >= level.time or r.cleared and elapsed >= level.min then return complete(p, r, level, now) end
  if now >= r.renew then send(p, now) end
end

local function announce(msLeft)
  CnR.sendRole("civ", "cnr:waves:site", event.x, event.y, event.z, msLeft)
end

CnR.every(Config.tick, function()
  local now = System.GetTime()
  if event and now >= event.endsAt then
    announce(0)
    event = nil
  end
  if event and now >= event.renew then -- powtarzane dla tych, którzy weszli później
    event.renew = now + cfg.renew
    announce(math.floor(event.endsAt - now))
  end
  for _, p in pairs(CnR.players) do
    if p.waves then
      update(p, now)
    elseif event and free(p) and not event.joined[p.account] and now >= (p.cooldowns.waves or 0)
      and CnR.near(p, event, cfg.radius) and begin(p, event, now) then
      event.joined[p.account] = true
    end
  end
end)

if CnR.addActivity then
  CnR.addActivity("waves", function(online) return online.civ >= 1 end, function(now)
    if event then return false end
    local spots = {}
    for _, place in ipairs(Config.places) do
      if place.kind == "point" and not place.disabled then spots[#spots + 1] = place end
    end
    if #spots == 0 then return false end
    local spot = spots[math.random(#spots)]
    event = { x = spot.x, y = spot.y, z = spot.z, endsAt = now + cfg.duration, renew = now, joined = {} }
    CnR.sayAll("waves_event", cfg.duration // Config.minute)
    return true
  end, function() return event ~= nil, event and math.max(0, event.endsAt - System.GetTime()) end)
end
