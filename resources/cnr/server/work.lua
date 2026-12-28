-- Auta, broń, zadania i zdarzenia na serwerze.

local function send(player, kind, x, y, z) CnR.send(player, "cnr:job", kind, x, y, z) end

local function enoughLevel(player, level)
  if player.level >= level then return true end
  CnR.say(player, "low_level", level)
end

local function ownedCar(player, key)
  for _, car in ipairs(CnR.carsOf(player)) do
    if car.car_key == key then return true end
  end
end

CnR.on("cnr:car:buy", { CnR.str(16) }, { role = "civ", alive = true }, function(player, key)
  local car = Config.cars[key]
  if not car then return end
  if not CnR.inBase(player) then return CnR.say(player, "not_in_base") end
  if not enoughLevel(player, car.level) then return end
  if ownedCar(player, key) then return CnR.say(player, "car_owned") end
  if not CnR.addMoney(player, -car.price) then return CnR.say(player, "no_money") end
  if not CnR.addCar(player, key) then return CnR.addMoney(player, car.price) end
  CnR.say(player, "car_bought", key, car.price)
end)

CnR.on("cnr:car:call", { CnR.str(16) }, { role = "civ", alive = true }, function(player, key)
  local car = Config.cars[key]
  if not car then return end
  if not ownedCar(player, key) then return CnR.say(player, "car_not_owned") end
  if CnR.inChase(player) then return CnR.say(player, "car_chase") end
  if not CnR.ready(player, "car", Config.carCooldown) then return CnR.say(player, "wait") end
  CnR.send(player, "cnr:car:spawn", car.model)
end)

CnR.on("cnr:car:service", {}, { alive = true }, function(player)
  local list = Config.serviceCars[player.role]
  if not list then return CnR.say(player, "work_no_role") end
  if player.role == "civ" then
    if not (player.job and player.job.kind == "courier") then return CnR.say(player, "car_no_courier") end
  elseif not CnR.inBase(player) then
    return CnR.say(player, "not_in_base")
  end
  local best
  for _, car in ipairs(list) do
    if player.level >= car.level and (not best or car.level > best.level) then best = car end
  end
  if not best then return CnR.say(player, "low_level", list[1].level) end
  if not CnR.ready(player, "car", Config.carCooldown) then return CnR.say(player, "wait") end
  CnR.send(player, "cnr:car:spawn", best.model)
end)

local function atGunShop(player)
  if CnR.inBase(player) then return true end
  for _, place in ipairs(Config.places) do
    if place.kind == "guns" and CnR.near(player, place, Config.robbery.radius) then return true end
  end
end

CnR.on("cnr:weapon:buy", { CnR.str(16) }, { alive = true }, function(player, key)
  local weapon = Config.weapons[key]
  if not weapon then return end
  if not atGunShop(player) then return CnR.say(player, "weapon_where") end
  if player.stars > 0 then return CnR.say(player, "weapon_wanted") end
  if not enoughLevel(player, weapon.level) then return end
  if not CnR.addMoney(player, -weapon.price) then return CnR.say(player, "no_money") end
  CnR.send(player, "cnr:weapon:give", weapon.id, weapon.ammo)
  CnR.say(player, "weapon_bought", key, weapon.price)
end)

-- Zadania

-- losowe miejsce w przedziale odległości, a gdy żadne nie pasuje: najbliższe dalsze niż minimum
local function pickTarget(from)
  local fitting, nearest, nearestAt = {}, nil, math.huge
  for _, place in ipairs(Config.places) do
    local d = CnR.distance(from, place)
    if d >= Config.job.minDistance then
      if d <= Config.job.maxDistance then fitting[#fitting + 1] = place end
      if d < nearestAt then nearest, nearestAt = place, d end
    end
  end
  if #fitting > 0 then return fitting[math.random(#fitting)] end
  return nearest
end

local function endJob(player)
  if not player.job then return end
  player.job = nil
  send(player, "", 0, 0, 0)
end

CnR.onReset(endJob)

CnR.on("cnr:job:start", { CnR.str(16) }, { alive = true }, function(player, kind)
  local job = Config.jobs[kind]
  if not job then return end
  if player.role ~= job.role then return CnR.say(player, "job_wrong_role") end
  if player.job then return CnR.say(player, "job_busy") end
  if player.stars > 0 then return CnR.say(player, "job_wanted") end
  if player.rob then return CnR.say(player, "job_rob") end
  -- gracz "blisko siebie" = ma świeżą pozycję
  if not CnR.near(player, player, 0) then return CnR.say(player, "work_no_pos") end
  local target = pickTarget(player.pos)
  if not target then return end
  if not CnR.ready(player, "job", Config.job.cooldown) then return CnR.say(player, "wait") end

  local meters = CnR.distance(player.pos, target)
  local km = meters / 1000
  player.job = {
    kind = kind, x = target.x, y = target.y, z = target.z,
    startedAt = System.GetTime(),
    minTime = meters / Config.job.maxSpeed * 1000,
    pay = math.floor(Config.job.base + Config.job.perKm * km),
    xp = math.floor(Config.job.xpBase + Config.job.xpPerKm * km),
  }
  send(player, kind, target.x, target.y, target.z)
end)

CnR.on("cnr:job:reach", {}, { alive = true }, function(player)
  local job = player.job
  -- bez komunikatu: klient zgłasza sam, a pozycja na serwerze bywa o sekundę w tyle
  if not job or not CnR.near(player, job, Config.job.radius) then return end
  local left = job.startedAt + job.minTime - System.GetTime()
  if left > 0 then return CnR.say(player, "job_too_fast", math.ceil(left / 1000)) end
  endJob(player) -- najpierw kasujemy, potem płacimy: wypłata tylko raz
  CnR.addMoney(player, job.pay)
  CnR.addXp(player, job.xp)
  CnR.say(player, "job_done", job.pay, job.xp)
end)

CnR.on("cnr:job:quit", {}, {}, function(player)
  if not player.job then return CnR.say(player, "job_none") end
  endJob(player)
  CnR.say(player, "job_quit")
end)

-- Zdarzenia na serwerze

local event -- {kind, x, y, z, endsAt, sentAt, since = {[player] = ms}}
local nextAt = System.GetTime() + Config.event.interval

local function loggedIn()
  local list = {}
  for _, player in pairs(CnR.players) do
    if player.account then list[#list + 1] = player end
  end
  return list
end

local function announce(msLeft)
  for _, player in ipairs(loggedIn()) do
    CnR.send(player, "cnr:event", event.kind, event.x, event.y, event.z, msLeft)
  end
end

local function startEvent(now)
  local kind = math.random(2) == 1 and "bank" or "convoy"
  local places = {}
  for _, place in ipairs(Config.places) do
    local fits = place.kind == "bank"
    if kind == "convoy" then fits = place.kind == "point" or place.kind == "shop" end
    if fits then places[#places + 1] = place end
  end
  local place = places[math.random(#places)]
  event = { kind = kind, x = place.x, y = place.y, z = place.z,
    endsAt = now + Config.event.duration, sentAt = now, since = {} }
  CnR.bankOpen = kind == "bank"
  announce(Config.event.duration)
end

local function stopEvent()
  announce(0)
  event = nil
  CnR.bankOpen = false
end

local function takeConvoy(player)
  local e = Config.event
  if player.role == "civ" then
    local cash = math.random(e.convoyMin, e.convoyMax)
    player.loot = player.loot + cash
    CnR.addStars(player, e.convoyStars, true)
    CnR.addXp(player, e.convoyXp)
    CnR.sayAll("convoy_robbed", player.name)
    CnR.say(player, "convoy_loot", cash)
  else
    CnR.addMoney(player, e.secureReward)
    CnR.addXp(player, e.secureXp)
    CnR.sayAll("convoy_secured", player.name)
  end
end

-- kto najdłużej stoi przy gotówce co najmniej holdTime; wyjście z kręgu zeruje czas
local function convoyWinner(now)
  local winner, winnerSince
  for _, player in ipairs(loggedIn()) do
    if (player.role == "civ" or player.role == "cop") and not player.dead
        and not CnR.jailed(player) and not player.job and not player.rob
        and CnR.near(player, event, Config.event.radius) then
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
  local now = System.GetTime()
  for _, player in pairs(CnR.players) do
    if player.job and now - player.job.startedAt >= Config.job.timeout then
      endJob(player)
      CnR.say(player, "job_timeout")
    end
  end

  if event then
    local winner = event.kind == "convoy" and convoyWinner(now)
    if winner then
      -- najpierw koniec zdarzenia: błąd przy wypłacie nie da drugiej nagrody
      stopEvent()
      takeConvoy(winner)
    elseif now >= event.endsAt then
      stopEvent()
    elseif now - event.sentAt >= 5000 then -- dla tych, którzy weszli w trakcie
      event.sentAt = now
      announce(event.endsAt - now)
    end
  end

  if now >= nextAt then
    nextAt = now + Config.event.interval
    if not event and #loggedIn() > 0 then startEvent(now) end
  end
end)
