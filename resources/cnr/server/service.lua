-- Zadania z etapami: transport krwi (medyk), poszukiwanie świadka (policjant) i taksówka (cywil).
-- O etapie i przejściu dalej decyduje tylko serwer; klient dostaje w cnr:job jedynie bieżący cel.
-- Śmierć, areszt, wyjście i /quit kończą je jak inne zadania (player.job, server/work.lua).

local cfg, blood, witness, taxi = Config.job, Config.service.blood, Config.service.witness, Config.service.taxi

-- szpital najbliższy (far = false) albo najdalszy (far = true) od punktu, nie bliżej niż min
local function hospital(from, min, far)
  local best, bestAt
  for _, place in ipairs(Config.places) do
    if place.kind == "hospital" and not place.disabled then
      local d = CnR.distance(from, place)
      if d >= min and (not best or (d > bestAt) == far) then best, bestAt = place, d end
    end
  end
  return best
end

-- nowy etap: minimalny czas z odległości, więc teleport nic nie przyspiesza
local function leg(player, kind, target, msLeft)
  local job, now = player.job, System.GetTime()
  local d = CnR.distance(player.pos, target)
  job.kind, job.target, job.x, job.y, job.z = kind, target, target.x, target.y, target.z
  job.legAt, job.minTime, job.deadline = now, d / cfg.maxSpeed * 1000, msLeft and now + msLeft
  job.km = job.km + d / 1000
  CnR.send(player, "cnr:job", kind, target.x, target.y, target.z, msLeft)
end

-- wołane z cnr:job:start po sprawdzeniu roli, gwiazdek i zajętości
function CnR.startService(player, task)
  local target
  if task == "blood" then target = hospital(player.pos, 0, false)
  else target = CnR.pickTarget(player.pos) end
  if not target then return CnR.say(player, "not_now") end
  if not CnR.ready(player, "job", cfg.cooldown) then return CnR.say(player, "wait") end
  player.job = { service = true, task = task, stop = 1, km = 0, startedAt = System.GetTime() }
  leg(player, task, target)
end

local function finish(player, job)
  local counts = Config.service[job.task].counts
  local bonus = CnR.bonus(player, counts)
  local pay = math.floor((cfg.base + cfg.perKm * job.km) * bonus)
  local xp = math.floor((cfg.xpBase + cfg.xpPerKm * job.km) * bonus)
  CnR.endJob(player) -- najpierw kasujemy, potem płacimy: wypłata tylko raz
  CnR.pay(player, pay)
  CnR.addXp(player, xp)
  CnR.say(player, "job_done", pay, xp)
  CnR.did(player, counts)
end

-- pasażer wsiada i wysiada tylko z auta, które prawie stoi
local function stopped(player)
  if player.onFoot and CnR.ready(player, "taxi_car", 15000) then CnR.say(player, "taxi_car") end
  return not player.onFoot and player.speed <= taxi.stop
end

local function ride(player, job)
  local now, target = System.GetTime(), CnR.pickTarget(player.pos)
  if job.kind == "taxi" then
    if player.stars > 0 or not target then
      CnR.endJob(player)
      return CnR.say(player, player.stars > 0 and "taxi_wanted" or "not_now")
    end
    local d = CnR.distance(player.pos, target)
    job.fare, job.tipUntil = d / 1000, now + d / taxi.speed * 1000
    return leg(player, "taxidrop", target)
  end
  local bonus = CnR.bonus(player, "taxi") * (1 + taxi.streak * math.min(job.stop - 1, taxi.max))
  local fast = now <= job.tipUntil
  local pay = math.floor((taxi.base + taxi.perKm * job.fare) * bonus * (1 + (fast and taxi.tip or 0)))
  local xp = math.floor((taxi.xpBase + taxi.xpPerKm * job.fare) * bonus)
  local ride = job.stop
  -- najpierw następny etap, potem zapłata: wypłata tylko raz; startedAt, bo limit czasu jest na kurs
  job.stop, job.startedAt = ride + 1, now
  if target then leg(player, "taxi", target) else CnR.endJob(player) end
  CnR.pay(player, pay)
  CnR.addXp(player, xp)
  CnR.say(player, fast and "taxi_tip" or "taxi_done", ride, pay, xp)
  CnR.did(player, "taxi")
end

local function arrived(player, job)
  if job.task == "taxi" then return ride(player, job) end
  if job.kind == "blood" then
    -- drugi szpital, a gdy nie ma: zwykłe miejsce
    local target = hospital(job.target, cfg.minDistance, true) or CnR.pickTarget(job.target)
    if not target then
      CnR.endJob(player)
      return CnR.say(player, "not_now")
    end
    local msLeft = math.floor(CnR.distance(player.pos, target) / blood.speed * 1000) + blood.extra
    return leg(player, "blooddrop", target, msLeft)
  end
  if job.task == "witness" and job.stop < witness.stops then
    local target = CnR.pickTarget(player.pos)
    if not target then
      CnR.endJob(player)
      return CnR.say(player, "not_now")
    end
    job.stop = job.stop + 1
    CnR.say(player, "witness_clue", witness.stops - job.stop + 1)
    return leg(player, "witness", target)
  end
  finish(player, job)
end

CnR.every(Config.tick, function()
  local now = System.GetTime()
  for _, player in pairs(CnR.players) do
    local job = player.job
    if job and job.service then
      if job.deadline and now >= job.deadline then
        CnR.endJob(player)
        CnR.say(player, "blood_late")
      elseif CnR.able(player) and now - job.legAt >= job.minTime
          and CnR.near(player, job, cfg.radius) and (job.task ~= "taxi" or stopped(player)) then
        arrived(player, job)
      end
    end
  end
end)
