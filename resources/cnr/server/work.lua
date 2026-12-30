-- Zadania i zdarzenia na serwerze.

local function send(player, kind, x, y, z) CnR.send(player, "cnr:job", kind, x, y, z) end

-- Zadania

-- losowe miejsce w przedziale odległości, a gdy żadne nie pasuje: najbliższe dalsze niż minimum
local function pickTarget(from, kind)
  local fitting, nearest, nearestAt = {}, nil, math.huge
  for _, place in ipairs(Config.places) do
    local d = CnR.distance(from, place)
    if (not kind or place.kind == kind) and not place.disabled and not place.inside and not place.atBase and d >= Config.job.minDistance then
      if d <= Config.job.maxDistance then fitting[#fitting + 1] = place end
      if d < nearestAt then nearest, nearestAt = place, d end
    end
  end
  if #fitting > 0 then return fitting[math.random(#fitting)] end
  return nearest
end
CnR.pickTarget = pickTarget

-- Zadania graczy, których rozłączyło: konto -> { job, role, at }. Skok, napad i wyścig przepadają.
-- ponytail: tylko w pamięci, restart serwera kasuje; do bazy, gdy restarty będą częste
local paused = {}

local function endJob(player)
  if not player.job then return end
  if player.job.heist then return CnR.quitHeist(player) end
  if player.dead and not player.leaving and CnR.truckLost and CnR.truckLost(player) then return end
  if player.leaving and player.account and player.job.kind ~= "patrol" then
    paused[player.account] = { job = player.job, role = player.role, at = System.GetTime() }
  end
  player.job = nil
  send(player, "", 0, 0, 0)
end

CnR.onReset(endJob)
CnR.endJob = endJob

-- rola z przerwanego zadania albo nil, gdy nie ma do czego wracać (także: brak miejsca w policji)
function CnR.pausedRole(player)
  local old = paused[player.account]
  if old and (System.GetTime() - old.at > Config.job.resume or CnR.jailed(player) or not CnR.roleFree(old.role)) then
    paused[player.account], old = nil, nil
  end
  return old and old.role
end

-- Ten sam cel i zapłata, ale droga od nowa z miejsca startu i bez premii za szybkość, więc rozłączenie nic nie skraca.
function CnR.resumeJob(player)
  local old, now = paused[player.account], System.GetTime()
  if not old then return end
  paused[player.account] = nil
  local job, msLeft = old.job, nil
  if job.cargo or job.kind == "courier" then return CnR.resumeTruck(player, job, old.at) end
  local d = CnR.distance(Config.spawn, job)
  if job.deadline then -- co najmniej tyle, ile zajmuje droga
    local left = job.deadline - (old.at - (job.smuggle and job.startedAt or 0))
    msLeft = math.floor(math.max(left, d / (job.smuggle and Config.smuggle.speed or Config.service.blood.speed) * 1000))
    job.deadline = job.smuggle and msLeft or now + msLeft
  end
  job.startedAt, job.legAt, job.tipUntil, job.rushed = now, now, 0, true
  job.minTime = d / Config.job.maxSpeed * 1000
  player.job = job
  if job.kind == "export" then CnR.send(player, "cnr:export", CnR.exportCar()) end -- klient jeszcze nie zna modelu
  CnR.send(player, "cnr:job", job.kind, job.x, job.y, job.z, msLeft)
  CnR.say(player, "job_resumed")
end

-- czego nie wolno zaczynać w trakcie innych rzeczy; true = powiedziano graczowi, czemu nie
function CnR.occupied(player)
  local key = player.job and "job_busy" or player.rob and "job_rob" or player.race and "race_busy"
    or player.mission and "mission_busy"
    or not CnR.near(player, player, 0) and "work_no_pos" -- "blisko siebie" = ma świeżą pozycję
  if key then CnR.say(player, key) end
  return key
end

local function startJob(player, kind, target, pay, xp)
  player.job = {
    target = target, kind = kind, x = target.x, y = target.y, z = target.z,
    startedAt = System.GetTime(),
    minTime = CnR.distance(player.pos, target) / Config.job.maxSpeed * 1000,
    pay = math.floor(pay * CnR.bonus(player, kind)), xp = math.floor(xp * CnR.bonus(player, kind)),
  }
  send(player, kind, target.x, target.y, target.z)
end

local patrol = Config.jobs.patrol

local function priority()
  for _, p in pairs(CnR.players) do
    if p.stars > 0 then return true end
  end
  return false
end

local function dispatch(p, now, wanted)
  local job = p.job
  if job and job.kind == "patrol" then
    if wanted or p.role ~= "cop" then
      endJob(p)
      return CnR.say(p, "patrol_priority")
    end
    local pos = CnR.position(p)
    if pos and p.prev and job.last and pos ~= job.last and pos.at - job.last.at <= Config.pos.maxAge then
      job.metres = job.metres + CnR.distance(pos, job.last)
    end
    job.last = pos
    job.since = p.onFoot and CnR.near(p, job, patrol.radius) and (job.since or now) or nil
  elseif wanted or p.role ~= "cop" or not CnR.free(p) then
    p.offer = nil
  elseif CnR.position(p) and now >= (p.cooldowns.job or 0) and now >= (p.cooldowns.patrolPay or 0)
    and CnR.ready(p, "dispatch", patrol.offer) then
    p.offer = pickTarget(p.pos, "point")
    if p.offer then CnR.say(p, "patrol_offer_chat", math.floor(CnR.distance(p.pos, p.offer))) end
  end
end

local function requestJob(player, kind)
  if kind == "truck" then
    if not CnR.occupied(player) then CnR.openTrucker(player) end
    return
  end
  local job = Config.jobs[kind] or Config.service[kind]
  if not job then return end
  if player.role ~= job.role then return CnR.say(player, "job_wrong_role") end
  if player.stars > 0 then return CnR.say(player, "job_wanted") end
  if CnR.occupied(player) then return end
  if Config.service[kind] then return CnR.startService(player, kind) end
  local target
  if kind == "patrol" then
    if priority() then return CnR.say(player, "patrol_priority") end
    if System.GetTime() < (player.cooldowns.patrolPay or 0) then return CnR.say(player, "wait") end
    target = player.offer
    if not target or target.disabled or CnR.distance(player.pos, target) < Config.job.minDistance then
      target = pickTarget(player.pos, "point")
    end
  else
    target = pickTarget(player.pos)
  end
  if not target then return CnR.say(player, "job_none") end
  if not CnR.ready(player, "job", Config.job.cooldown) then return CnR.say(player, "wait") end

  local km = CnR.distance(player.pos, target) / 1000
  startJob(player, kind, target, Config.job.base + Config.job.perKm * km, Config.job.xpBase + Config.job.xpPerKm * km)
  if kind == "patrol" then
    local call = player.job
    player.offer, call.last, call.metres = nil, player.pos, 0
    call.limit, call.required = patrol.limit, km * 1000 * patrol.travel
    call.minTime = math.max(call.minTime, patrol.minTime)
  end
end

CnR.on("cnr:job:start", { CnR.str(16) }, { alive = true }, requestJob)

-- Eksport: jedno poszukiwane auto naraz. Serwer nie widzi modelu auta, więc ufa klientowi; chroni przed tym
-- minimalny czas dojazdu i przerwa po dostawie.
local export, exportCar = Config.export, nil
local exportUntil = 0
function CnR.exportCar() return exportCar end

local function announceExport()
  CnR.sendRole("civ", "cnr:export", exportCar)
end

local function newExport()
  local others = {}
  for _, model in ipairs(export.models) do
    if model ~= exportCar then others[#others + 1] = model end
  end
  exportCar, exportUntil = others[math.random(#others)], System.GetTime() + export.rotate
  announceExport()
end

CnR.every(export.broadcast, function() -- powtarzane dla tych, którzy weszli później
  if System.GetTime() >= exportUntil then newExport() else announceExport() end
end)

CnR.on("cnr:export:start", {}, { role = "civ", alive = true }, function(player)
  if CnR.occupied(player) then return end
  if export.docks.disabled then return CnR.say(player, "not_now") end
  if CnR.near(player, export.docks, export.minDistance) then return CnR.say(player, "export_too_close") end
  if System.GetTime() < (player.cooldowns.export or 0) then return CnR.say(player, "wait") end
  startJob(player, "export", export.docks, export.reward, export.xp)
  local theft = Config.crimes.theft
  if CnR.ready(player, "crime:theft", theft.cooldown) then CnR.addCrime(player, theft, false) end
end)

local function finishJob(player, job)
  endJob(player) -- najpierw kasujemy, potem płacimy: wypłata tylko raz
  if job.kind == "export" then
    player.cooldowns.export = System.GetTime() + export.cooldown
    player.loot = player.loot + job.pay
    newExport()
    CnR.say(player, "export_done", job.pay, job.xp)
  else
    CnR.pay(player, job.pay)
    CnR.say(player, "job_done", job.pay, job.xp)
  end
  CnR.addXp(player, job.xp)
  CnR.did(player, job.kind)
end

CnR.on("cnr:patrol", { CnR.oneOf({ "arrest", "force" }) }, { role = "cop", alive = true }, function(p, result)
  local job, now = p.job, System.GetTime()
  if not job or job.kind ~= "patrol" or priority() or job.target.disabled or not p.onFoot
    or not CnR.near(p, job, patrol.radius) or not job.since or now - job.since < Config.police.arrestTime
    or now - job.startedAt < job.minTime or now - job.startedAt >= job.limit then return end
  if job.metres < job.required then
    if not job.warned then CnR.say(p, "patrol_route", math.ceil(job.required - job.metres)) end
    job.warned = true
    return
  end
  if not CnR.ready(p, "patrolPay", Config.job.cooldown) then return end
  if result == "force" then
    job.pay, job.xp = math.floor(job.pay * patrol.force), math.floor(job.xp * patrol.force)
  end
  finishJob(p, job)
end)

CnR.on("cnr:job:reach", {}, { alive = true }, function(player)
  local job = player.job
  -- bez komunikatu: klient zgłasza sam, a pozycja na serwerze bywa o sekundę w tyle
  if not job or job.kind == "patrol" or job.heist or job.service or job.smuggle or job.cargo or not CnR.near(player, job, Config.job.radius) then return end
  if Config.jobs[job.kind] and Config.jobs[job.kind].onFoot and not player.onFoot then return end
  local left = job.startedAt + job.minTime - System.GetTime()
  if left > 0 then return CnR.say(player, "job_too_fast", math.ceil(left / 1000)) end
  finishJob(player, job)
end)

CnR.on("cnr:job:quit", {}, { alive = true }, function(player)
  if not player.job then return CnR.say(player, "job_none") end
  endJob(player)
  CnR.say(player, "job_quit")
end)

-- Zdarzenia na serwerze

local event -- {kind, x, y, z, endsAt, sentAt, since = {[player] = ms}}

local function announce(msLeft)
  local x, y, z, radius = event.x, event.y, event.z, 0
  if event.kind == "case" then -- prawdziwego punktu nie wysyłamy, patrz server/case.lua
    if msLeft > 0 then x, y, z, radius = CnR.caseHint(event) else x, y, z = 0.0, 0.0, 0.0 end
  end
  CnR.sendEvent(event.kind, x, y, z, msLeft, radius)
end

local function hotLeft()
  if event and event.kind == "hot" then return math.max(0, event.endsAt - System.GetTime()) end
  return 0
end

function CnR.hotBonus(placeId, cash)
  if hotLeft() == 0 or not CnR.near(Config.places[placeId], event, Config.event.hotRadius) then return 0 end
  return math.floor(cash * Config.event.hotBonus * CnR.crowd())
end

CnR.on("cnr:hot", {}, {}, function(player)
  local left = hotLeft()
  if left == 0 then return CnR.say(player, "hot_none") end
  CnR.say(player, "event_hot", math.ceil(left / Config.minute), Config.event.hotBonus * 100)
end)

local function eventPlace(kind)
  local centres = Config.event.hotPlaces
  if kind == "hot" then
    local place = Config.places[centres[math.random(#centres)]]
    return not place.disabled and place or nil
  end
  if kind == "bank" then -- kasa stoi w środku, a placesWhere zwraca tylko miejsca na dworze
    local banks = {}
    for _, place in ipairs(Config.places) do
      if place.kind == "bank" and not place.disabled then banks[#banks + 1] = place end
    end
    return CnR.pick(banks)
  end
  return CnR.pick(CnR.placesWhere(function(place)
    if kind == "convoy" then return place.kind == "point" or place.kind == "shop" end
    if kind == "case" then return place.kind ~= "base" end -- w bazie wchodzi się do gry
    return false
  end))
end

local function startEvent(kind, now)
  local place = eventPlace(kind)
  if not place then return false end
  event = { target = place, kind = kind, x = place.x, y = place.y, z = place.z,
    endsAt = now + Config.event.duration, sentAt = now, since = {} }
  CnR.bankOpen = kind == "bank"
  CnR.case = kind == "case" and event or nil
  announce(Config.event.duration)
  return true
end

local function stopEvent()
  announce(0)
  event, CnR.case = nil, nil
  CnR.bankOpen = false
end

-- Po zmianie odległości stary czas i stawka nie obowiązują.
function CnR.stopPlaceWork(place)
  if CnR.stopPlaceRace then CnR.stopPlaceRace(place) end
  for _, player in pairs(CnR.players) do
    if player.job and player.job.target == place then
      endJob(player)
      CnR.say(player, "job_quit")
    end
  end
  for account, old in pairs(paused) do
    if old.job.target == place then paused[account] = nil end -- rozłączeni też nie wrócą do starego miejsca
  end
  if event and event.target == place then stopEvent() end
end

local function takeConvoy(player)
  local e, bonus = Config.event, CnR.bonus(player, "convoy") * CnR.crowd()
  if player.role == "civ" then
    local cash = math.floor(math.random(e.convoyMin, e.convoyMax) * bonus)
    player.loot = player.loot + cash
    CnR.addCrime(player, Config.crimes.convoy, true)
    CnR.addXp(player, math.floor(e.convoyXp * bonus))
    CnR.sayAll("convoy_robbed", player.name)
    CnR.say(player, "convoy_loot", cash)
  else
    CnR.pay(player, math.floor(e.secureReward * bonus))
    CnR.addXp(player, math.floor(e.secureXp * bonus))
    CnR.sayAll("convoy_secured", player.name)
  end
  CnR.did(player, "convoy")
end

-- kto najdłużej stoi przy gotówce co najmniej holdTime; wyjście z kręgu zeruje czas
local function convoyWinner(now)
  local winner, winnerSince
  for _, player in pairs(CnR.players) do
    if CnR.free(player) and player.role ~= "med" and player.role ~= "mech" and CnR.near(player, event, Config.event.radius) then
      local since = event.since[player] or now
      event.since[player] = since
      if now - since >= Config.event.holdTime and (not winner or since < winnerSince) then
        winner, winnerSince = player, since
      end
    else
      event.since[player] = nil
    end
  end
  return winner
end

CnR.every(Config.tick, function()
  local now, wanted = System.GetTime(), priority()
  for account, old in pairs(paused) do
    if now - old.at > Config.job.resume then paused[account] = nil end
  end
  for _, player in pairs(CnR.players) do
    if player.role == "cop" or player.offer or player.job and player.job.kind == "patrol" then dispatch(player, now, wanted) end
    if player.firstTruck and player.role == "civ" and player.stars == 0 and CnR.free(player)
      and CnR.position(player) and now >= (player.cooldowns.job or 0) then
      CnR.firstTruck(player)
      if player.job then CnR.say(player, "first_truck_chat", player.job.pay, player.job.xp) end
    end
    local job = player.job
    -- NIESPRAWDZONE w grze: ruch między raportami auta przerywa rozładunek.
    if job and job.cargo then CnR.tickTruck(player, job, now) job = player.job end
    if job and job.cargo and job.since and not CnR.truckStopped(player, job) then job.since = nil end
    if job and now - job.startedAt >= (job.limit or Config.job.timeout) then
      endJob(player)
      CnR.say(player, "job_timeout")
    end
  end

  if event then
    local winner, take
    if event.kind == "convoy" then
      winner, take = convoyWinner(now), takeConvoy
    elseif event.kind == "case" and now < event.endsAt then
      winner, take = CnR.caseFinder(event), CnR.takeCase
    end
    if winner then
      -- najpierw koniec zdarzenia: błąd przy wypłacie nie da drugiej nagrody
      stopEvent()
      take(winner)
    elseif now >= event.endsAt then
      -- wzgórze i obławę zamyka znikający licznik; tu bez tego zdarzenie znikłoby po cichu
      stopEvent()
      CnR.sayAll("event_end")
    elseif now - event.sentAt >= 5000 then -- dla tych, którzy weszli w trakcie
      event.sentAt = now
      announce(event.endsAt - now)
    end
  end
end)

-- kiedy które zdarzenie ma sens; wybiera server/director.lua
local function enabled(kind) return CnR.oneOf(Config.event.kinds)(kind) end
local function needsCiv(online) return online.civ >= 1 end
for _, spec in ipairs({
  { "bank", needsCiv }, { "hot", needsCiv },
  { "convoy", function(online) return online.total >= 2 end },
  { "case", function(online) return online.total >= 1 end },
}) do
  local kind, fits = spec[1], spec[2]
  CnR.addActivity(kind, function(online) return enabled(kind) ~= nil and fits(online) end,
    function(now) return startEvent(kind, now) end,
    function()
      if not event or event.kind ~= kind then return false end
      return true, math.max(0, event.endsAt - System.GetTime())
    end, function(now) event.endsAt = now end)
end
